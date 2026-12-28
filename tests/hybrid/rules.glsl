#version 450
// Once per snapshot, classify intervals instead of synchronizing every tick.
// Only branch choices leave the GPU. Zero always delegates to the original code.
layout(local_size_x=64) in;
layout(set=0,binding=0,std430) readonly buffer Specs { vec4 values[]; };
layout(set=0,binding=1,std430) writeonly buffer Decisions { uint decision[]; };
layout(push_constant,std430) uniform Params {
    uint road_count;
    uint total;
    uint speed_bins;
    uint model_count;
} params;

// One 25 cm square, all four wheel centres, one complete 200 m road period.
// The extra millimetre around the half-cell accounts for FP32 coordinates.
uint surface(uint i) {
    uint model=i/(800u*64u);
    float x=(float(i%64u)+0.5)*0.25-8.0;
    float s=(float((i/64u)%800u)+0.5)*0.25;
    bool dry=true, wet=true;
    for (uint w=0u; w<4u; ++w) {
        vec2 wheel=values[model*4u+w].xy;
        float lateral=x+wheel.x;
        float z=mod(s-wheel.y,200.0);
        if (abs(lateral)>=7.1-0.126) return 0u;
        // Exclude the bounding box of the elliptical hollow and the speed bump.
        if (abs(lateral+4.54)<=1.0/1.85+0.126 && abs(z-62.0)<=1.0/0.94+0.126) return 0u;
        if (abs(z-146.0)<=0.75+0.126) return 0u;
        dry=dry && abs(z-104.0)>20.0+0.126;
        wet=wet && abs(z-104.0)<12.0-0.126;
    }
    // Mixed cells are uniform only on routes without wet patches.
    return dry ? 1u : (wet ? 2u : 3u);
}

// If the upper bound of braking reserve is below even the lowest
// time-headway distance, no braking calculation is needed in this bin.
// The caller enforces reaction <= 30 ticks and deceleration >= 15 m/s^2.
uint headway_only(uint i) {
    uint n=params.speed_bins;
    uint group=i/(n*n);
    float headway=values[params.model_count*4u+group].x;
    float v=float((i/n)%n), u=float(i%n);
    float extra=max(0.0,(v+1.0)*(v+1.0)/30.0-u*u/48.0);
    return extra+0.001 < v*(headway-0.5) ? 1u : 0u;
}

void main() {
    uint i=gl_GlobalInvocationID.x;
    if (i>=params.total) return;
    if (i<params.road_count) decision[i]=surface(i);
    else decision[i]=headway_only(i-params.road_count);
}
