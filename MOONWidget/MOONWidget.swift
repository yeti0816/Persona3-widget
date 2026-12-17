import WidgetKit
import SwiftUI

private let seoul = TimeZone(identifier: "Asia/Seoul")!

struct MoonEntry: TimelineEntry {
    let date: Date
    let phase: Double
}

struct MoonProvider: TimelineProvider {
    func placeholder(in context: Context) -> MoonEntry { MoonEntry(date: Date(), phase: 0.5) }
    func getSnapshot(in context: Context, completion: @escaping (MoonEntry) -> Void) {
        completion(MoonEntry(date: Date(), phase: MoonMath.phase(Date())))
    }
    func getTimeline(in context: Context, completion: @escaping (Timeline<MoonEntry>) -> Void) {
        let now = Date()
        let entry = MoonEntry(date: now, phase: MoonMath.phase(now))
        var cal = Calendar(identifier: .gregorian); cal.timeZone = seoul
        let hour = cal.component(.hour, from: now)
        let minute = cal.component(.minute, from: now)
        let seconds = cal.component(.second, from: now)
        let add = hour == 0 ? 1 : (15 - minute % 15)
        let next = cal.date(byAdding: .minute, value: add, to: now)!.addingTimeInterval(Double(-seconds))
        completion(Timeline(entries: [entry], policy: .after(next)))
    }
}

enum MoonMath {
    static func phase(_ date: Date) -> Double {
        let reference = Date(timeIntervalSince1970: 947182440) // 2000-01-06 18:14 UTC new moon
        let month = 29.530588853 * 86400
        let x = date.timeIntervalSince(reference) / month
        return x - floor(x)
    }
}

struct MoonGlyph: View {
    let phase: Double
    private var illumination: Double { (1 - cos(2 * .pi * phase)) / 2 }
    var body: some View {
        GeometryReader { proxy in
            let d = min(proxy.size.width, proxy.size.height)
            ZStack {
                Circle().fill(Color(red: 0.035, green: 0.07, blue: 0.20))
                Circle().fill(Color(red: 1, green: 0.88, blue: 0.18))
                    .overlay(alignment: .leading) {
                        Ellipse()
                            .fill(Color(red: 0.035, green: 0.07, blue: 0.20))
                            .frame(width: max(1, d * abs(1 - 2 * illumination)), height: d * 1.08)
                            .offset(x: illumination > 0.5 ? -d * 0.22 : d * 0.22)
                    }
                    .clipShape(Circle())
            }
            .overlay(Circle().stroke(Color.yellow, lineWidth: max(2, d * 0.025)))
        }
        .aspectRatio(1, contentMode: .fit)
    }
}

struct Polygon: Shape {
    let pts: [CGPoint]
    func path(in rect: CGRect) -> Path {
        var p = Path()
        guard let first = pts.first else { return p }
        p.move(to: first); pts.dropFirst().forEach { p.addLine(to: $0) }; p.closeSubpath()
        return p
    }
}

struct AngularBackdrop: View {
    let shadow: Bool
    var body: some View {
        GeometryReader { g in
            let w = g.size.width, h = g.size.height
            ZStack {
                (shadow ? Color(red: 0, green: 0.16, blue: 0.08) : Color(red: 0.015, green: 0.07, blue: 0.34))
                Polygon(pts: [.init(x: 0,y: h*0.34), .init(x: w*0.82,y: 0), .init(x: w,y: h*0.08), .init(x: w*0.2,y: h*0.52)])
                    .fill(shadow ? Color.green.opacity(0.78) : Color.blue)
                Polygon(pts: [.init(x: 0,y: h*0.68), .init(x: w*0.72,y: h*0.38), .init(x: w,y: h*0.52), .init(x: w*0.2,y: h)])
                    .fill(shadow ? Color.green.opacity(0.48) : Color(red: 0.02, green: 0.22, blue: 0.78))
                Polygon(pts: [.init(x: 0,y: h*0.86), .init(x: w*0.55,y: h*0.63), .init(x: w*0.72,y: h*0.70), .init(x: w*0.12,y: h)])
                    .fill(shadow ? Color.green : Color(red: 0.20, green: 0.55, blue: 1)).opacity(0.85)
            }
        }
    }
}

struct MOONWidgetView: View {
    let entry: MoonEntry
    private var cal: Calendar { var c = Calendar(identifier: .gregorian); c.timeZone = seoul; return c }
    private var shadow: Bool { cal.component(.hour, from: entry.date) == 0 }
    private var full: Bool { abs(entry.phase - 0.5) < 0.035 }
    private var dateText: String {
        let f = DateFormatter(); f.locale = Locale(identifier: "ko_KR"); f.timeZone = seoul; f.dateFormat = "M/d E"
        return f.string(from: entry.date)
    }
    private var timeText: String {
        let f = DateFormatter(); f.locale = Locale(identifier: "ko_KR"); f.timeZone = seoul; f.dateFormat = "a h:mm"
        return f.string(from: entry.date)
    }
    var body: some View {
        GeometryReader { g in
            ZStack {
                AngularBackdrop(shadow: shadow)
                HStack(spacing: 8) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(dateText).font(.system(size: g.size.width*0.105, weight: .black))
                            .foregroundStyle(.white).lineLimit(1).minimumScaleFactor(0.65)
                        Text(shadow ? "섀도 타임" : timeText)
                            .font(.system(size: g.size.width*0.105, weight: .heavy))
                            .foregroundStyle(shadow ? Color.green : Color.cyan)
                            .lineLimit(1).minimumScaleFactor(0.55)
                    }.frame(maxWidth: .infinity, alignment: .leading)
                    VStack(spacing: 4) {
                        if full && !shadow {
                            Text("FULL MOON").font(.system(size: g.size.width*0.035, weight: .bold))
                                .foregroundStyle(.yellow).lineLimit(1)
                        }
                        MoonGlyph(phase: entry.phase).frame(width: g.size.height*0.66, height: g.size.height*0.66)
                    }.frame(width: g.size.width*0.31)
                }.padding(.horizontal, g.size.width*0.055).padding(.vertical, 8)
            }.clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }
}

@main
struct MOONWidget: Widget {
    let kind = "MOONWidget"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: MoonProvider()) { entry in
            MOONWidgetView(entry: entry)
        }
        .configurationDisplayName("MOON")
        .description("날짜, 시간, 달의 위상을 보여줍니다.")
        .supportedFamilies([.systemMedium])
    }
}
