shader_type canvas_item;

void fragment() {
	// Get the texture color at the current pixel
    vec4 texture_color = texture(TEXTURE, UV);

    // Calculate the luminance of the texture color
    float luminance = dot(texture_color.rgb, vec3(0.299, 0.587, 0.114));

    // Define the threshold for dark colors
    float threshold = 0.5;
	
	if (texture_color.a < 0.01) {
        discard;
    }
	
	// Check if the current pixel is black
    if (luminance < threshold || texture_color.rgb == vec3(110, 62, 56)) {
		COLOR = texture_color;
	} else {	
		// Calculate the offset based on time and speed
	    float offset = TIME * 0.10;

	    // Calculate the diagonal position
	    float diagonal_pos = (UV.x + UV.y) / .5;

	    // Shift the diagonal position based on the offset
	    float shifted_diagonal_pos = diagonal_pos + offset;

	    // Calculate the shimmer color
	    vec4 shimmer_color = vec4(1.0, 1.0, 1.0, 1.0);
	    shimmer_color *= sin(shifted_diagonal_pos * 16.0);

	    // Mix the texture color and shimmer color
	    vec4 final_color = mix(texture_color, shimmer_color, 0.1);

	    // Output the final color
	    COLOR = final_color;
	}
}
