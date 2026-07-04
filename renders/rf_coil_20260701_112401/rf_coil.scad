// Bobina de RF (solenoide) — gerado por rf_coil.py
$fn = 32;
former_D = 85.000; coil_len = 60.000; N = 8; wire = 1.200; Rc = 43.100;
color("orange") translate([0,0,-coil_len/2])
    linear_extrude(height=coil_len, twist=-360*N, slices=128, $fn=20) translate([Rc,0]) circle(d=wire, $fn=16);
color([0.8,0.8,0.85,0.35]) difference() {                 // former (tubo fino p/ referência)
    cylinder(h=coil_len*1.1, d=former_D, center=true);
    cylinder(h=coil_len*1.1+2, d=former_D-3, center=true);
}
