import Foundation
@main enum Checks {
 static func main(){
  var s=Session()
  func check(_ input:Session.Request,_ expected:Session.Effect) {
    let got=s.handle(input)
    precondition(got==expected)
    print("OK",input,got)
  }
  check(.baseline(41),.none)
  check(.appeared(41),.none)
  check(.ended(41),.none)
  check(.appeared(42),.start)
  check(.appeared(42),.none)
  check(.manual,.none)
  check(.ended(41),.none)
  check(.finish,.none)
  check(.appeared(42),.none)
  check(.manual,.start)
  check(.ended(42),.cancel)
  check(.appeared(43),.start)
  check(.ended(43),.cancel)
  check(.manual,.start)
  check(.appeared(44),.none)
  check(.appeared(45),.none)
  check(.finish,.none)
  check(.appeared(44),.none)
  check(.ended(44),.none)
  check(.appeared(46),.start)
  precondition(s.generation==5)
  print("PASS cold, repeat, manual, slow, stale, terminate and relaunch")
 }
}
