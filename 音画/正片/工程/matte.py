import cv2,numpy as np, json
cv2.setNumThreads(2)
p=cv2.imread('原稿/4K白璃.JPG')
r=p[:,:,2].astype('float32');g=p[:,:,1].astype('float32')
a=cv2.GaussianBlur(r*.78+g*.22,(3,3),.54)
m=(a>89).astype('uint8')
n,l,stats,_=cv2.connectedComponentsWithStats(m)
ind=np.argsort(stats[1:,-1])[::-1]+1;print(stats[ind[:12]])
m=(l==ind[0]).astype('uint8')
cs,h=cv2.findContours(m,cv2.RETR_CCOMP,cv2.CHAIN_APPROX_SIMPLE)
data=[]
for i,c in sorted(enumerate(cs),key=lambda q:-cv2.contourArea(q[1])):
 x,y,w,hh=cv2.boundingRect(c)
 if cv2.contourArea(c)<65 or (x>1000 and x+w<3060 and y>1170 and y+hh<3170):continue
 p=cv2.approxPolyDP(c,1.15,True)[:,0].tolist()
 if len(p)>2:data.append(p)
print(len(data),[len(i) for i in data[:15]])
json.dump(data,open('工程/silhouette.json','w'))
