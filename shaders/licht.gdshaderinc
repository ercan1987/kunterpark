// Weiches Licht wie durch Knete: Rot reicht am weitesten in den Schatten, dadurch wird der Übergang warm statt grau.
void light() {
	float nl = dot(NORMAL, LIGHT);
	vec3 w = smoothstep(vec3(-0.34, -0.22, -0.16), vec3(0.92), vec3(nl));
	vec3 l = LIGHT_COLOR * ATTENUATION / PI;
	DIFFUSE_LIGHT += l * w + l * BACKLIGHT * (0.35 + 0.65 * clamp(-nl, 0.0, 1.0)) * (1.0 - w.g);
	vec3 h = normalize(LIGHT + VIEW + vec3(0.0, 1e-4, 0.0));
	float r = ROUGHNESS * ROUGHNESS;
	float nh = clamp(dot(NORMAL, h), 0.0, 1.0);
	float d = nh * nh * (r * r - 1.0) + 1.0;
	SPECULAR_LIGHT += l * min(r * r / (d * d), 14.0) * (1.0 - r) * (1.0 - r) * 0.13 * SPECULAR_AMOUNT * smoothstep(0.0, 0.25, nl);
}
