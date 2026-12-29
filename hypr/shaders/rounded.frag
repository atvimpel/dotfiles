#version 300 es

// rounded screen corners

precision mediump float;

in vec2 v_texcoord;
layout(location = 0) out vec4 fragColor;
uniform sampler2D tex;

const float RADIUS = 24.0;        // corner radius in buffer pixels
const vec3  FILL   = vec3(0.0);   // what the cut corners become

void main() {
    vec2 size = vec2(textureSize(tex, 0));
    vec2 p    = v_texcoord * size;

    // distance to the nearest edge on each axis
    vec2 edge = min(p, size - p);

    // signed distance to the rounded-rect silhouette, positive = outside
    vec2  d    = max(RADIUS - edge, 0.0);
    float dist = length(d) - RADIUS;

    // 1px feather so the arc isn't jagged
    float mask = 1.0 - smoothstep(-0.5, 0.5, dist);

    vec4 pix = texture(tex, v_texcoord);
    fragColor = vec4(mix(FILL, pix.rgb, mask), 1.0);
}
