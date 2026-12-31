shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx, cull_disabled;
// Baumkronen: kugelige Büschel aus Blätterkarten (UV2 = Ort auf der Karte), sonst wie toy
#define LAUB
#include "res://shaders/toy.gdshaderinc"
