import SwiftUI
import WatchKit

@main struct FlappyWatchApp: App {
    var body: some Scene { WindowGroup { GameView() } }
}
struct Pipe { var x: CGFloat; var center: CGFloat; var scored = false }
struct GameView: View {
    @AppStorage("best") var best = 0
    @State private var score = 0
    @State private var phase = 0
    @State private var y: CGFloat = 0.5
    @State private var velocity: CGFloat = 0
    @State private var pipes: [Pipe] = []
    let timer = Timer.publish(every: 1.0/30, on: .main, in: .common).autoconnect()
    var body: some View {
        GeometryReader { geo in
            ZStack {
                Canvas { c, s in
                    func box(_ x: CGFloat,_ y: CGFloat,_ w: CGFloat,_ h: CGFloat,_ color: Color) {
                        c.fill(Path(CGRect(x:x*s.width,y:y*s.height,width:w*s.width,height:h*s.height)),with:.color(color))
                    }
                    box(0,0,1,1,Color(red:0.35,green:0.76,blue:0.9))
                    for p in pipes {
                        let top = p.center-0.18, bottom = p.center+0.18
                        box(p.x,0,0.17,top,.green); box(p.x,bottom,0.17,0.94-bottom,.green)
                        box(p.x-0.015,top-0.035,0.20,0.035,.green); box(p.x-0.015,bottom,0.20,0.035,.green)
                        box(p.x+0.025,0,0.025,top-0.035,.mint); box(p.x+0.025,bottom+0.035,0.025,0.905-bottom,.mint)
                    }
                    box(0,0.94,1,0.06,.brown); box(0,0.93,1,0.015,.green)
                    box(0.23,y-0.045,0.14,0.09,.black)
                    box(0.24,y-0.037,0.12,0.074,.yellow)
                    box(0.24,y,0.055,0.025,.orange)
                    box(0.31,y-0.03,0.04,0.035,.white)
                    box(0.335,y-0.025,0.015,0.02,.black)
                    box(0.35,y+0.005,0.045,0.025,.orange)
                }
                VStack { Text("\(score)").font(.system(size:32,weight:.heavy,design:.monospaced)).shadow(radius:2); Spacer() }.padding(.top,22)
                if phase != 1 {
                    VStack(spacing:5) {
                        Text(phase == 0 ? "FLAPPY WATCH" : "GAME OVER").font(.system(size:16,weight:.heavy,design:.monospaced))
                        Text("Best: \(best)").font(.caption)
                        Text("Tap to \(phase == 0 ? "play" : "retry")").font(.caption2)
                    }.padding(9).background(.black.opacity(0.78),in:RoundedRectangle(cornerRadius:10))
                }
            }.contentShape(Rectangle()).onTapGesture {
                if phase != 1 { score=0; y=0.5; pipes=[Pipe(x:1.05,center:0.5)]; phase=1 }
                velocity = -0.024
            }
        }.ignoresSafeArea().onReceive(timer) { _ in tick() }
    }
    func tick() {
        guard phase == 1 else { return }
        velocity += 0.0015; y += velocity
        for i in pipes.indices {
            pipes[i].x -= 0.012
            let p = pipes[i]
            if p.x+0.185 > 0.23 && p.x-0.015 < 0.395 && (y-0.045 < p.center-0.18 || y+0.045 > p.center+0.18) { end(); return }
            if !p.scored && p.x+0.185 < 0.23 { pipes[i].scored=true; score += 1 }
        }
        if y < 0.045 || y > 0.885 { end(); return }
        pipes.removeAll { $0.x < -0.22 }
        if (pipes.last?.x ?? 0) < 0.43 { pipes.append(Pipe(x:1.05,center:CGFloat.random(in:0.29...0.68))) }
    }
    func end() { phase=2; best=max(best,score); WKInterfaceDevice.current().play(.failure) }
}
