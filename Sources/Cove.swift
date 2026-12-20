import SwiftUI

struct Cove: View {
    let time: Double
    var body: some View {
        Canvas { c, size in
            c.scaleBy(x:size.width/400,y:size.height/400)
            let t = time.truncatingRemainder(dividingBy:8)
            func pt(_ x:Double,_ y:Double)->CGPoint { CGPoint(x:x,y:y) }
            func oval(_ x:Double,_ y:Double,_ rx:Double,_ ry:Double)->Path {
                Path(ellipseIn:CGRect(x:x-rx,y:y-ry,width:2*rx,height:2*ry))
            }
            func shade(_ colors:[Color],_ a:CGPoint,_ b:CGPoint)->GraphicsContext.Shading {
                .linearGradient(Gradient(colors:colors),startPoint:a,endPoint:b)
            }
            func gray(_ v:Double)->Color { Color(white:v) }
            let sea = Color(red:0.01,green:0.14,blue:0.23)
            c.fill(Path(CGRect(x:0,y:0,width:400,height:400)),with:.radialGradient(Gradient(colors:[.cyan,sea,.black]),center:pt(385,-35),startRadius:0,endRadius:470))
            for i in 0..<7 {
                let x = 225+Double(i)*37+5*sin(t+Double(i))
                var p = Path()
                p.move(to:pt(x,0)); p.addLine(to:pt(x+14,0)); p.addLine(to:pt(x-76,350)); p.addLine(to:pt(x-145,350))
                c.fill(p,with:shade([.white.opacity(0.13),.clear],pt(x,0),pt(x,330)))
            }
            func rock(_ x:Double,_ y:Double,_ r:Double,_ seed:Double,_ light:Double) {
                var points = [CGPoint]()
                for i in 0..<12 {
                    let a = Double(i)*Double.pi/6+seed
                    let d = r*(0.9+0.14*sin(seed*15+Double(i)*4.2))
                    points.append(pt(x+d*cos(a),y+0.84*d*sin(a)))
                }
                var p = Path()
                p.addLines(points); p.closeSubpath()
                let top = light*(0.87+0.13*sin(seed))
                c.fill(p,with:shade([gray(top),gray(top*0.42),gray(0.025)],pt(x+r*0.2,y-r*0.75),pt(x-r*0.32,y+r*0.7)))
                for i in 0..<12 {
                    let a = points[i], b = points[(i+1)%12]
                    var face = Path()
                    face.addLines([a,b,pt(x+r*0.28,y-r*0.28)])
                    c.fill(face,with:.color((i%3 == 0 ? Color.white : .black).opacity(0.085+0.07*cos(seed+Double(i)))))
                    if a.y < y-r*0.35 {
                        var edge = Path();edge.move(to:a);edge.addLine(to:b)
                        c.stroke(edge,with:.color(.white.opacity(top*0.56)),lineWidth:1.1)
                    }
                }
            }
            c.fill(oval(130,234,184,202),with:.color(.black))
            for j in 0..<2 {
                for i in 0..<15 {
                    let n = Double(i), a = -3.55+n*0.255
                    let d = 193-Double(j)*40
                    rock(129+d*cos(a),225+d*sin(a),48+12*cos(n*8),n+Double(j)*3,j==0 ? 0.54 : 0.29)
                }
            }
            for i in 0..<11 {
                let n = Double(i)
                rock(n*43,335+18*cos(n),55,n+16,0.28)
            }
            // The head stays anchored in the mouth of the cave.
            let phase = min(1,max(0,(t<4 ? t-0.4 : 7.6-t)/2.8))
            let reach = phase*phase*(3-2*phase)
            var fish = c
            fish.translateBy(x:139+132*reach,y:246-57*reach+2*sin(3*t))
            fish.rotate(by:.radians(-0.25-0.23*reach+0.026*sin(2*t)))
            fish.opacity = 0.12+0.88*reach
            var head = Path()
            head.move(to:pt(-182,-18))
            head.addCurve(to:pt(-3,-48),control1:pt(-105,10),control2:pt(-69,-50))
            head.addCurve(to:pt(98,-17),control1:pt(38,-48),control2:pt(104,-35))
            head.addQuadCurve(to:pt(92,-8),control:pt(101,-12))
            head.addQuadCurve(to:pt(-4,7),control:pt(34,-13))
            head.addLine(to:pt(6,43))
            head.addCurve(to:pt(-182,70),control1:pt(-65,58),control2:pt(-100,95))
            head.closeSubpath()
            let teal = Color(red:0.02,green:0.8,blue:0.8)
            fish.fill(head,with:shade([.white,.mint,teal,.blue,sea],pt(10,-48),pt(-20,74)))
            var skin = fish
            skin.clip(to:head)
            for i in 0..<65 {
                let n = Double(i)
                let x = -115+(n*41).truncatingRemainder(dividingBy:139)
                let y = -44+(n*23).truncatingRemainder(dividingBy:78)
                skin.fill(oval(x,y,2.4+sin(n),1.6),with:.color(sea.opacity(0.19)))
            }
            skin.fill(head,with:shade([.black,.clear],pt(-133,0),pt(-12,0)))
            let gap = 0.19+0.06*sin(3.2*t)
            var jaw = fish
            jaw.rotate(by:.radians(gap))
            var lower = Path()
            lower.move(to:pt(-16,6))
            lower.addQuadCurve(to:pt(88,0),control:pt(48,15))
            lower.addCurve(to:pt(-22,53),control1:pt(93,20),control2:pt(50,41))
            lower.closeSubpath()
            jaw.fill(lower,with:shade([.white,.mint,.cyan,sea],pt(42,1),pt(38,53)))
            var mouth = Path()
            mouth.move(to:pt(-5,7));mouth.addQuadCurve(to:pt(92,-8),control:pt(34,-13))
            mouth.addLine(to:pt(87,87*sin(gap))); mouth.addQuadCurve(to:pt(-5,7),control:pt(49,16+38*gap))
            fish.fill(mouth,with:.color(Color(red:0.015,green:0.05,blue:0.12)))
            for i in 0..<11 {
                let n = Double(i),x = 16+n*7
                let y = -9+0.0019*(x-63)*(x-63)
                var tooth = Path()
                tooth.addLines([pt(x,y-1),pt(x+4,y-1),pt(x+0.6,y+4+(i==10 ? 5 : 0))])
                fish.fill(tooth,with:.color(.white))
                let h = 8-0.002*(x-32)*(x-32)
                var bottom = Path()
                bottom.addLines([pt(x,h+1),pt(x+4,h+1),pt(x+1,h-3)])
                jaw.fill(bottom,with:.color(.white))
            }
            fish.fill(oval(26,-24,11,11),with:.color(.white))
            fish.fill(oval(27,-24,9,9),with:.color(.blue))
            fish.fill(oval(28,-25,6.7,7),with:.color(.black))
            fish.fill(oval(30,-28,2.6,2.6),with:.color(.white))
            fish.fill(oval(84,-24,3,1.8),with:.color(sea))
            for i in 0..<5 { rock(8,108+Double(i)*49,68,Double(i),0.38) }
            for i in 0..<13 {
                let n = Double(i)
                rock(33*n,312+22*sin(n*0.6-1),39+13*cos(n*2),n+12,0.5)
                rock(35*n,382+14*sin(n),51,n+3,0.33)
            }
            for i in 0..<28 {
                let n = Double(i)
                let y = 316-(n*39+t*(11+n/3)).truncatingRemainder(dividingBy:330)
                let x = 319+(n*29).truncatingRemainder(dividingBy:82)+4*sin(t+n)
                let r = 1.2+1.1*cos(n)
                c.stroke(oval(x,y,r,r),with:.color(.white.opacity(0.48)),lineWidth:0.8)
            }
        }
    }
}
