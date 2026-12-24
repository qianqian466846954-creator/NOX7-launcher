// Real-time source. The UI writes only an arm time, a limit and a stop flag.
// The audio thread owns the sample cursor and publishes progress with atomics.
#include <AudioToolbox/AudioToolbox.h>
#include <stdatomic.h>
#include <stdlib.h>
#include <math.h>
#include <mach/mach_time.h>

typedef struct {
    _Atomic(uint64_t) start;
    _Atomic(uint32_t) limit;
    _Atomic(uint32_t) cursor;
    _Atomic(bool) stopped;
    double framesPerTick;
    uint32_t count;
    const float *pcm[2];
    float gain;
} ArkVoiceState;

static inline void *arkCreate(const float *l,const float *r,uint32_t n,bool muted){
    ArkVoiceState *s = calloc(1,sizeof(ArkVoiceState));
    if (!s) return NULL;
    s->pcm[0]=l; s->pcm[1]=r; s->count=n; s->gain=muted?0:1;
    mach_timebase_info_data_t t;
    mach_timebase_info(&t);
    s->framesPerTick = 48000.0 * t.numer / (1.e9*t.denom);
    atomic_init(&s->start,0);
    atomic_init(&s->limit,n);
    atomic_init(&s->cursor,0);
    atomic_init(&s->stopped,false);
    return s;
}
static inline void arkArm(void *p,uint64_t t){ atomic_store(&((ArkVoiceState*)p)->start,t); }
static inline void arkCut(void *p,uint32_t limit){ atomic_store(&((ArkVoiceState*)p)->limit,limit); }
static inline void arkStop(void *p){ atomic_store(&((ArkVoiceState*)p)->stopped,true); }
static inline uint32_t arkCursor(void *p){ return atomic_load(&((ArkVoiceState*)p)->cursor); }
static inline bool arkActive(void *p){
    ArkVoiceState *s=p;
    return atomic_load(&s->start)>0 && !atomic_load(&s->stopped) && arkCursor(p)<atomic_load(&s->limit);
}
static inline OSStatus arkRender(void *p, const AudioTimeStamp *ts, UInt32 frames, AudioBufferList *out){
    ArkVoiceState *s = p;
    if(out->mNumberBuffers != 2) return kAudio_ParamError;
    for(unsigned ch=0;ch<2;ch++){
        if (!out->mBuffers[ch].mData || out->mBuffers[ch].mDataByteSize < frames*sizeof(float)) return kAudio_ParamError;
        memset(out->mBuffers[ch].mData,0,frames*sizeof(float));
    }
    if (!arkActive(p)) return noErr;
    uint32_t pos = arkCursor(p), limit = atomic_load(&s->limit), first=0;
    if (!pos) {
        uint64_t start=atomic_load(&s->start);
        if (ts->mHostTime < start) {
            double delay=(start-ts->mHostTime)*s->framesPerTick;
            if (delay >= frames) return noErr;
            first=(uint32_t)llround(delay);
        }
    }
    if (limit>s->count || pos>=limit) return noErr;
    uint32_t n=(frames-first < limit-pos)?frames-first:limit-pos;
    for(unsigned ch=0;ch<2;ch++){
        float *dst=out->mBuffers[ch].mData;
        for(uint32_t i=0;i<n;i++){
            uint32_t remain=limit-pos-i;
            float gain=(limit<s->count && remain<=384)?s->gain*(remain-1)/384.f:s->gain;
            dst[first+i]=s->pcm[ch][pos+i]*gain;
        }
    }
    atomic_store(&s->cursor,pos+n);
    return noErr;
}
