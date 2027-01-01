shader_type spatial;
render_mode diffuse_lambert_wrap, specular_schlick_ggx, cull_disabled;
// Landschaft der Länder, siehe scripts/world/wilds.gd
#define WILD
#include "res://shaders/alt/toy.gdshaderinc"
