shader_type canvas_item;

uniform sampler2D symbol_texture: filter_linear_mipmap;
uniform vec2 symbol_position;
uniform float symbol_scale = 2.0;
uniform float frequency: hint_range(0.0, 2.0, 0.01) = 0.2;
uniform float strength: hint_range(0.0, 1.0, 0.01) = 0.05;
uniform float wind: hint_range(0.0, 50.0, 0.1) = 20.;
uniform vec2 position;
uniform vec2 size = vec2(80., 53.);
uniform vec4 color: source_color = vec4(0., 0.251, 0.102, 1.);
uniform float rotation;

vec2 rotate_vec2(vec2 v, float angle) {
    float s = sin(angle);
    float c = cos(angle);
    return mat2(vec2(c, -s), vec2(s, c)) * v;
}

void fragment() {
    vec2 screen_size = 1. / SCREEN_PIXEL_SIZE;
    vec2 screen_uv = SCREEN_UV;
    vec2 rotated_uv = rotate_vec2(screen_uv - 0.5, rotation) + 0.5;

    float x = rotated_uv.x - 0.5;
    float y = (1.0 - rotated_uv.y) - 0.5;
	vec2 flag_uv = vec2(rotated_uv.x, rotated_uv.y) * vec2(symbol_scale * 1.77, symbol_scale) + symbol_position;
	
    vec2 pixel = screen_size * vec2(x, y);

    x = pixel.x - rotate_vec2(position, -rotation).x;
    y = pixel.y - rotate_vec2(position, -rotation).y;

    float a = TIME * wind;
	
	vec4 flag_color = texture(symbol_texture, flag_uv);
    
	// top and bottom wave bounds
    float top    = x * sin(TIME) * 0.1 + size.y + sin(frequency * (x - a)) * x * strength;
    float bottom = sin((x - a) * frequency) * x * strength - size.y + x * sin(TIME) * 0.1;

    // distance from each inequality
    float d0 = y - bottom;   // inside if >= 0
    float d1 = top - y;      // inside if >= 0
    float d2 = x + size.x;   // inside if >= 0
    float d3 = size.x - x;   // inside if >= 0

    // signed distance = min across constraints
    float dist = min(min(d0, d1), min(d2, d3));

    // antialias
    float aa = fwidth(dist);
    float alpha = smoothstep(0.0, aa, dist);

    // pick color depending on x
    vec4 base_col = (x < -40.0 ? vec4(1.0) : color);

    // premultiplied alpha to avoid colored edge
	if (flag_color.a == 0.) {
    	COLOR = vec4(base_col.rgb, base_col.a * alpha);
	} else {
		COLOR = flag_color;
	}
}
