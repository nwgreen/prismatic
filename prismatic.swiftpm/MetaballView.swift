import SwiftUI
import Metal
import MetalKit

// Ray-marching SDF metaballs rendered entirely on the GPU.
// Three spheres orbit each other; smooth-min unions their distance fields so
// they merge into a single blobby surface as they pass through each other.
// No geometry is built on the CPU — the surface is implicit in the shader.

private let shaderSource = """
#include <metal_stdlib>
using namespace metal;

struct Uniforms { float time; float aspect; };

struct Frag { float4 pos [[position]]; float2 uv; };

vertex Frag metaballVert(uint vid [[vertex_id]]) {
    float2 p[6] = {
        float2(-1,-1), float2( 1,-1), float2(-1, 1),
        float2(-1, 1), float2( 1,-1), float2( 1, 1),
    };
    Frag o; o.pos = float4(p[vid], 0, 1); o.uv = p[vid]; return o;
}

// Polynomial smooth-min — blends two distance fields into one
float smin(float a, float b, float k) {
    float h = clamp(0.5 + 0.5*(b-a)/k, 0.0, 1.0);
    return mix(b, a, h) - k*h*(1.0-h);
}

float scene(float3 p, float t) {
    float3 a = float3(sin(t*0.71)*0.90, cos(t*0.53)*0.70, sin(t*0.37)*0.40);
    float3 b = float3(cos(t*0.83)*0.90, sin(t*0.61)*0.70, cos(t*0.91)*0.55);
    float3 c = float3(sin(t*1.13)*0.60, cos(t*0.43)*0.55, sin(t*0.79)*0.75);
    float d = smin(length(p-a)-0.55, length(p-b)-0.50, 0.48);
    return smin(d,                   length(p-c)-0.45, 0.48);
}

float3 calcNormal(float3 p, float t) {
    float2 e = float2(0.001, 0);
    return normalize(float3(
        scene(p+e.xyy,t)-scene(p-e.xyy,t),
        scene(p+e.yxy,t)-scene(p-e.yxy,t),
        scene(p+e.yyx,t)-scene(p-e.yyx,t)
    ));
}

fragment float4 metaballFrag(Frag in [[stage_in]],
                              constant Uniforms& u [[buffer(0)]]) {
    // Aspect-corrected ray
    float3 ro = float3(0, 0, 3.5);
    float3 rd = normalize(float3(in.uv.x * u.aspect, in.uv.y, -1.6));

    // Sphere-trace
    float t = 0.0;
    bool hit = false;
    for (int i = 0; i < 96; i++) {
        float d = scene(ro + rd*t, u.time);
        if (d < 0.0009) { hit = true; break; }
        t += d;
        if (t > 8.0) break;
    }

    if (!hit) {
        // Deep-space background with a faint vertical gradient
        float g = (in.uv.y * 0.5 + 0.5) * 0.06;
        return float4(g*0.4, g*0.5, g + 0.02, 1.0);
    }

    float3 p = ro + rd*t;
    float3 n = calcNormal(p, u.time);

    float3 l1  = normalize(float3( 1.5, 2.0, 2.5));
    float3 l2  = normalize(float3(-2.0,-1.0, 1.0));
    float  diff  = max(dot(n, l1), 0.0);
    float  diff2 = max(dot(n, l2), 0.0) * 0.35;
    float  spec  = pow(max(dot(reflect(rd, n), l1), 0.0), 52.0);
    float  fres  = pow(1.0 - abs(dot(n, -rd)), 2.6);

    float3 tint = float3(0.40, 0.85, 0.95);            // same as crystal tint
    float3 col  = tint * (0.06 + diff*0.55 + diff2) + spec*0.85;
    col = mix(col, float3(0.88, 0.96, 1.0), fres*0.60);

    return float4(col, mix(0.50, 0.94, fres));
}
"""

// MARK: - MTKView coordinator (self-timing, no external state needed)

final class MetaballCoordinator: NSObject, MTKViewDelegate {
    private var pipeline:     MTLRenderPipelineState?
    private var commandQueue: MTLCommandQueue?
    private let startTime = CACurrentMediaTime()

    override init() {
        super.init()
        guard let device = MTLCreateSystemDefaultDevice(),
              let queue  = device.makeCommandQueue(),
              let lib    = try? device.makeLibrary(source: shaderSource, options: nil),
              let vert   = lib.makeFunction(name: "metaballVert"),
              let frag   = lib.makeFunction(name: "metaballFrag")
        else { return }

        commandQueue = queue

        let d = MTLRenderPipelineDescriptor()
        d.vertexFunction   = vert
        d.fragmentFunction = frag
        d.colorAttachments[0].pixelFormat          = .bgra8Unorm
        d.colorAttachments[0].isBlendingEnabled    = true
        d.colorAttachments[0].sourceRGBBlendFactor = .sourceAlpha
        d.colorAttachments[0].destinationRGBBlendFactor = .oneMinusSourceAlpha
        pipeline = try? device.makeRenderPipelineState(descriptor: d)
    }

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

    func draw(in view: MTKView) {
        guard let pipeline,
              let queue    = commandQueue,
              let passDesc = view.currentRenderPassDescriptor,
              let drawable = view.currentDrawable,
              let buf      = queue.makeCommandBuffer(),
              let enc      = buf.makeRenderCommandEncoder(descriptor: passDesc)
        else { return }

        struct Uniforms { var time: Float; var aspect: Float }
        let sz = view.drawableSize
        var u  = Uniforms(
            time:   Float(CACurrentMediaTime() - startTime),
            aspect: Float(sz.width / sz.height)
        )

        enc.setRenderPipelineState(pipeline)
        enc.setFragmentBytes(&u, length: MemoryLayout<Uniforms>.stride, index: 0)
        enc.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 6)
        enc.endEncoding()
        buf.present(drawable)
        buf.commit()
    }
}

// MARK: - SwiftUI wrapper

struct MetaballView: UIViewRepresentable {
    func makeCoordinator() -> MetaballCoordinator { MetaballCoordinator() }

    func makeUIView(context: Context) -> MTKView {
        let v = MTKView()
        v.device               = MTLCreateSystemDefaultDevice()
        v.delegate             = context.coordinator
        v.colorPixelFormat     = .bgra8Unorm
        v.clearColor           = MTLClearColorMake(0, 0, 0.02, 1)
        v.isPaused             = false
        v.enableSetNeedsDisplay = false
        v.backgroundColor      = .black
        return v
    }

    func updateUIView(_ view: MTKView, context: Context) {}
}

// MARK: - Tab-level view with caption

struct MetaballTab: View {
    var body: some View {
        ZStack(alignment: .bottom) {
            MetaballView()
                .ignoresSafeArea()

            VStack(spacing: 3) {
                Text("Meta-ball · SDF Ray-march")
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.55))
                Text("smooth-min union · 3 orbiting spheres · 96 steps / ray")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.28))
            }
            .padding(.bottom, 52)
        }
        .background(Color.black)
    }
}

#Preview { MetaballTab() }
