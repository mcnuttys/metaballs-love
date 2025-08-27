
// SDF code from https://iquilezles.org/articles/distfunctions2d/

#define MAX_SHAPES 100

#define SHAPE_CIRCLE 0

uniform int shapes_count;
uniform int shapes_types[MAX_SHAPES];
uniform vec2 shapes_positions[MAX_SHAPES];
uniform int shapes_radii[MAX_SHAPES];
uniform vec3 shapes_colors[MAX_SHAPES];

float sdCircle(vec2 pos, float r) {
    return length(pos) - r;
}

float opSmoothUnion(float d1, float d2, float k)
{
    float h = max(k-abs(d1-d2),0.0);
    return min(d1, d2) - h*h*0.25/k;
}

vec3 computeSDF(vec2 pos) {
    float sdf = 10000;
    float minDist = 10000;

    vec3 color = vec3(0, 0, 0);

    for(int i = 0; i < shapes_count; i++) {
        int type = shapes_types[i];

        if(type == SHAPE_CIRCLE)
        {
            float circle = sdCircle(shapes_positions[i] - pos, shapes_radii[i]);
            sdf = opSmoothUnion(sdf, circle, 25);
        
            if(sdf < 1 && circle < minDist) {
                minDist = circle;
                color = shapes_colors[i];
            }
        }
    }

    return color;
}

vec4 effect(vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords) {
    vec3 sdf = computeSDF(screen_coords);

    return vec4(sdf.rgb, 1);
}