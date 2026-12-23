shader_type spatial;
render_mode cull_front,unshaded;
void vertex(){VERTEX+=NORMAL*.012;}
void fragment(){ALBEDO=vec3(.035,.025,.09);}
