// ============================================================================
// Assembly conceitual do MPFM (Projeto Detalhado) — magneto 0,7T DEITADO (horizontal)
// sobre FRAME/skid no leito marinho; canister de eletronica PENDURADO no frame.
// Eixo de fluxo = X (horizontal). Z = vertical (cima). Geometria LIMPA -> STEP-able. mm.
// CONFORMIDADE: API 17S §5.7 (canister eletronica <=40°C, recuperavel), §5.11, API 6A (flanges).
// REPROJETO DN65 v2 (2026-06-22): flow bore 2-9/16" API 6A; bore magneto 104mm; barreira de pressao
// = LINER CERAMICO Al2O3 (NAO-condutor, RF-TRANSPARENTE; metal bloquearia o B1 -> skin-depth ~100um
// @29,9MHz). nz=9 (17 slices) p/ recuperar 0,7T. PILHA CONCENTRICA: RF + escudo RF (fenda ||B1) +
// gradiente + escudo gradiente (fenda ortogonal). Ver ../industrial-production/prototipo/REPROJETO_MAGNETO_BORE_2026.md
// ============================================================================

// ---- magneto (escolhido DN65 nz9: 3 cam x 17 slices, GA 0,704T / FEM 0,725T, bore 104mm) ----
N_SWEEP = 12;   // amostras do sweep que substitui hull() (importCSG do FreeCAD nao suporta hull)
mag_OD = 276; mag_L = 340; mag_bore = 104;     // nz=9 -> 17 slices -> mag_L 340; bore 104

// ---- PREPOL (rev AC 2026-07-09): dipolo Halbach 0,704T x 0,5m SEM homogeneidade, A MONTANTE ----
// Decisao: docs/ESTUDO_HALBACH_07T_VIABILIDADE.md par.5 + PLANO_PREPOL_SIZING_TE_2026 (F3/F4).
// Sem RF no prepol -> SEM liner ceramico (tubo de pressao NAO-magnetico duplex) e SEM homog/shim.
// Anel N52 potted em PU + casca fina = PRESSURE-TOLERANT (nao precisa vaso 1-atm). 41 kg imas.
// Forca axial prepol<->magneto @ gap 50mm: ~251 N atrativa (magpylib) -> jig de montagem + batente.
pp_ID = 90; pp_OD = 156; pp_L = 500; pp_shell = 6;  // anel (ID/OD/comprimento) + casca potted
pp_ext = pp_L + 160;                                // extensao upstream do spool/frame (hub novo)
fx     = -pp_ext/2;                                 // shift X do frame/plate (modulo cresceu p/ -X)
// pp_z (posicao do anel) definido apos spool_L (OpenSCAD avalia em ordem de arquivo)

// ---- LINER CERAMICO Al2O3 (689 bar, RF-TRANSPARENTE) + flow bore (horizontal) ----
flow_ID = 65; liner_wall = 9.5;         // DN65=2-9/16" API 6A; Al2O3 (FICHA: P_max>1000bar, RF-transparente)
liner_OD = flow_ID + 2*liner_wall;      // 84 (ceramica NAO-condutora: deixa o RF passar; metal bloquearia)
spool_L  = mag_L + 320;                 // +320 (rev G): flanges API 6A LIVRES das end covers t60
roi_ID   = 30;                          // ROI homogenea r<=15mm = nucleo de medicao
// rev AC: anel do PREPOL comeca APOS o clamp do hub upstream (z=-310..-336) -> gap magnetico
// efetivo ~100mm ate a end cover (-250); custo em P_eff do gas <2% (meter_models prepol.gap_m=0.10)
pp_z = -(spool_L/2 + 20 + pp_L/2);      // centro do anel prepol (upstream = -z antes de deitar)

// ---- PILHA CONCENTRICA no anel (anel = (104-84)/2 = 10mm/lado; pilha ~8,5mm + folga) ----
//   ordem do fluido p/ fora: liner Al2O3 | folga | RF coil | escudo RF | folga | gradiente | escudo grad | folga | bore
coil_L  = 240;                          // comprimento dos enrolamentos (dentro do bore)
slit_w  = 3;                            // largura da fenda anti-eddy (overlap capacitivo conceitual)
rf_in   = liner_OD + 1;  rf_out  = rf_in + 4;     // RF solenoide + former (D 85->89), a~43,5mm
gr_in   = rf_out + 3;    gr_out  = gr_in + 5;      // bobina de gradiente ENTRE coil e escudo (D 92->97)
fsh_in  = gr_out + 3;    fsh_out = fsh_in + 2;     // ESCUDO FARADAY = housing externo, 32 fendas axiais ||B1 (D 100->102, b~50,5; b/a~1,16; folga ate bore 104)

// ---- conexoes API 6A (flange 2-9/16" / 3-1/8" classe alta) ----
flange_OD = 210; flange_t = 44; bolt_pcd = 168; bolt_d = 24; n_bolts = 8;

// ---- carcaça/canister do magneto (1-atm) ----
// FEA colapso (fea_collapse_vessels.py + CalculiX): P_projeto=1,5x689=1033,5 bar (norma); escoamento governa.
// OD326 (pior caso) exigia t_estrut 18,1mm +CA3 = 21,1mm -> DECISAO: parede 22mm (=parede do magneto p/ ambos).
can_wall = 22; can_OD = mag_OD + 8 + 2*can_wall; can_L = mag_L + 40;   // can_OD=328 (cavidade mag_OD+8=284)

// ---- FRAME / skid no leito marinho ----
fr_L = spool_L + 140 + pp_ext;   // rev AC: +pp_ext p/ o PREPOL upstream (-X); +X inalterado (shift fx)
fr_W = 1000;              // largura Y (rev G): corredor ROV NAO corta mais a viga superior (integridade)
fr_H = 520;               // altura (Z) do mudmat ao topo
beam = 50;                // secao das vigas horizontais
post = 120;               // secao dos POSTES (rev H: DNV-ST-E273 — pilar >= base do padeye 110)
mud_t = 30;               // espessura do mudmat
// rev AB: frame ASSIMETRICO em Y — lado +Y (eletronica) FIXO; lado -Y (dummy) ESTENDIDO p/ afastar
// a base do dummy do magneto (a de eletronica NAO se mexe).
dummy_ext = 130;                 // extensao do frame/plate no lado -Y (dummy)
fr_Yp = fr_W/2;                  // borda +Y (eletronica) — FIXA (500)
fr_Yn = fr_W/2 + dummy_ext;      // borda -Y (dummy) — ESTENDIDA

// ---- PLATE de base (abaixo do magneto; carrega magneto em berços + canister eletronica) ----
plate_t   = 30;
plate_top = -can_OD/2 - 40;          // logo abaixo do magneto
plate_y0  = -fr_W/2 + beam;          // estende ate o lado +Y onde fica a eletronica

// ---- canister da ELETRONICA — em PÉ, base no PLATE, AO LADO do magneto (1-atm, <=40°C, RFPA+RFSoC+GPA+fonte) ----
// PROJETO_CANISTER_ELETRONICA §5.2: 1-atm Ti grau 5; P_projeto 1,5x689=1033,5 bar; CalculiX valida (sigma 539MPa<sy).
// FEA: OD200 exige so 14,1mm; mantido 16mm (mass-opt, SF_serv 2,22 >=1,5 por norma). (magneto e que foi p/ 22mm)
elec_OD = 200; elec_L = 350; elec_wall = 16;   // 16mm (mass-otimizado; CalculiX sigma 539MPa < sy 880)
elec_y  = can_OD/2 + elec_OD/2 + 25;     // ao lado do magneto (+Y), sobre o plate

// ---- DOCKING BASE + GUIA + STAB PLATE — conexao SOMENTE pela base (padrao SCM/SCMMB, API 17F) ----
// Modulo recuperavel por ROV pousa numa base; guide post central (alinhamento GROSSO=posicao) +
// 2 guide pins (alinhamento FINO/anti-rotacao); a stab plate (wet-mate power/sinal/fibra, familia
// Teledyne ODI Nautilus ROV/stab-mate) faz o MATE no ultimo curso; guide post = mandril de trava.
// As conexoes magneto<->eletronica saem pela BASE e correm POR BAIXO do skid ate o penetrador.
dock_OD = elec_OD + 40;  dock_H = 60;     // 240 — receiver baseplate sob o canister
post_D  = 50;  post_H = 150;              // guide post central (ponta conica) — alinh. grosso + mandril/trava
pin_D   = 25;  pin_H = 95;  pin_pcd = 170;// 2 guide pins anti-rotacao (alinh. fino), entram em buchas no modulo
stab_OD = 150; stab_t = 22;               // stab plate (placa de conexao wet-mate): macho no modulo, femea na base
/* [Visualizacao] */
explode = 120;    // [0:10:300] separação do canister de eletrônica (0 = assentado p/ STEP)
explode_d = 0;    // [0:10:300] separação da tampa dummy (0 = assentada p/ STEP)
corte   = 0;      // [0:1] 1 = seção no plano XZ (vê os internos)
foco    = "tudo"; // [tudo, modulo_fluxo, tampas, berco, eletronica, dock, conexoes, sensing, frame, dummy]
sem_estrutura = 0; // [0:1] 1 = OCULTA o frame/skid/padeyes (vê o miolo do medidor livre)
mostrar_roi = 0;   // [0:1] 1 = ANOTAÇÃO da região de medição (r<=15mm) — NÃO é peça física!
/* [Hidden] */

dock_top = plate_top + dock_H;            // face superior da docking base
elec_zbase = dock_top + 120;              // canister pousa ELEVADO sobre a guia/stab (nao flange-flat)

$fn = $preview ? 32 : 96;   // preview LEVE (F5, WSLg/software-GL); render/STEP full (F6)

// ----- modulo de fluxo (construido em torno do eixo Z; depois deitado p/ X) -----
module spool_z() {
    // rev L: conexao de CAMPO = HUB compacto + CLAMP CONNECTOR (API 17D PSL3G, gaxeta BX metal-metal,
    // acionamento por ROV torque tool — pratica de modulo recuperavel; flange APARAFUSADA so em oficina)
    difference() {
        union() {
            cylinder(h=spool_L, d=liner_OD, center=true);
            for (z=[-1,1]) translate([0,0,z*(spool_L/2-20)]) {
                cylinder(h=40, d1=liner_OD+26, d2=110, center=true);                    // HUB perfil compacto
            }
        }
        cylinder(h=spool_L+2, d=flow_ID, center=true);
    }
    for (z=[-1,1]) translate([0,0,z*(spool_L/2-20)]) {
        color("darkslategray") difference() {                                            // CLAMP (2 metades)
            cylinder(h=52, d=176, center=true);
            cylinder(h=56, d=136, center=true);
            cube([220, 14, 60], center=true);                                            // fenda entre metades
        }
        color("orangered") translate([0, 96, 0]) rotate([-90,0,0]) difference() {        // parafuso do clamp c/
            cylinder(h=26, d=36); translate([0,0,8]) cube([16,16,24], center=true); }    // bucket ROV (API 17H)
    }
}
module canister_z() {
    difference() {
        cylinder(h=can_L, d=can_OD, center=true);
        cylinder(h=can_L-2*can_wall, d=mag_OD+8, center=true);
        cylinder(h=can_L+2, d=liner_OD+6, center=true);
    }
}
module magnet_z() { difference() { cylinder(h=mag_L, d=mag_OD, center=true); cylinder(h=mag_L+2, d=mag_bore, center=true);} }
module roi_z()    { difference() { cylinder(h=mag_L, d=roi_ID+4, center=true); cylinder(h=mag_L+2, d=roi_ID, center=true);} }

// ----- PREPOL (rev AC): spool nao-magnetico + anel N52 potted + casca + hub upstream -----
module prepol_z() {
    ps0 = -spool_L/2;                       // encaixa no hub/clamp -z existente (field joint)
    ps1 = pp_z - pp_L/2 - 90;               // extremo upstream (novo hub)
    // spool de pressao NAO-magnetico (duplex/Inconel — SEM liner ceramico: nao ha RF aqui)
    color("lightsteelblue") translate([0,0,(ps0+ps1)/2]) difference() {
        cylinder(h=ps0-ps1, d=pp_ID-4, center=true);
        cylinder(h=ps0-ps1+2, d=flow_ID, center=true);
    }
    // anel Halbach dipolo N52 (potted em PU) + casca pressure-tolerant (nao e' vaso 1-atm)
    color([1,0.72,0.25]) translate([0,0,pp_z]) tube_z(pp_ID, pp_OD, pp_L);
    color("slategray")   translate([0,0,pp_z]) tube_z(pp_OD, pp_OD+2*pp_shell, pp_L+24);
    // HUB compacto + CLAMP no extremo upstream (mesmo padrao API 17D do spool principal)
    translate([0,0,ps1+20]) {
        cylinder(h=40, d1=110, d2=pp_ID-4+26, center=true);
        color("darkslategray") difference() {
            cylinder(h=52, d=176, center=true);
            cylinder(h=56, d=136, center=true);
            cube([220, 14, 60], center=true);
        }
        color("orangered") translate([0, 96, 0]) rotate([-90,0,0]) difference() {
            cylinder(h=26, d=36); translate([0,0,8]) cube([16,16,24], center=true); }
    }
}

// ----- PILHA CONCENTRICA: RF + escudos fendidos + gradiente -----
module tube_z(d_in,d_out,L) difference(){ cylinder(h=L,d=d_out,center=true); cylinder(h=L+2,d=d_in,center=true); }
module rf_coil_z()   tube_z(rf_in, rf_out, coil_L);
module grad_coil_z() tube_z(gr_in, gr_out, coil_L);
// ESCUDO FARADAY = housing externo; 32 fendas axiais ||B1 (pontes capacitivas de overlap nao desenhadas)
module faraday_z()   difference(){ tube_z(fsh_in, fsh_out, coil_L);
    for (i=[0:31]) rotate([0,0,i*360/32]) translate([fsh_out/2,0,0]) cube([4, slit_w, coil_L+2], center=true); }

module flow_module() {           // DEITADO: eixo de fluxo ao longo de X
    rotate([0,90,0]) {
        color("steelblue")          canister_z();
        color([0.93,0.93,0.88])     spool_z();        // LINER Al2O3 ceramico (RF-transparente; flanges metalicas)
        color("gold")               magnet_z();
        // rev R: NÃO há tubo interno — o sistema é FULL-BORE DN65 (o furo do liner É a tubulação,
        // conectada ao riser de produção pelos hubs/clamps). O ROI (r<=15mm) é região VIRTUAL de
        // medição no escoamento; opcionalmente anotada em transparência (mostrar_roi=1; fora do STEP).
        if (mostrar_roi) %color("tomato") roi_z();
        // --- pilha concentrica no anel ---
        color([0.85,0.55,0.25])     rf_coil_z();       // RF (cobre), a~43,5mm
        color("mediumpurple")       grad_coil_z();      // gradiente (entre coil e escudo)
        color("orange")             faraday_z();        // ESCUDO FARADAY = housing externo, 32 fendas axiais ||B1 (b/a~1,16)
        prepol_z();                                     // rev AC: PREPOL 0,704T x 0,5m a MONTANTE (-X)
    }
}

// ----- PLATE de base abaixo do magneto (carrega magneto + canister eletronica) -----
module plate() color("slategray") {
    y1 = elec_y + dock_OD/2 + 10;        // cobre a docking base da eletronica (+Y) — FIXA
    y0 = dummy_y - dock_OD/2 - 10;       // rev AB: estende -Y ate cobrir a base do dummy (afastada do magneto)
    translate([fx, (y0+y1)/2, plate_top - plate_t/2])          // rev AC: estendido p/ o prepol (-X)
        cube([spool_L + pp_ext, y1-y0, plate_t], center=true);
}

// ----- berços (saddles) que sobem do plate e cradlam o magneto -----
// bases de suporte do magneto: 2 pedestais CILINDRICOS verticais; topo cortado pela carcaça (cradle = cilindro invertido); base rente ao plate (nada abaixo)
sup_D = 160; sup_x = 100;   // rev I: borda 180 < tampa 190 (berço NÃO invade mais as end covers)
module saddles() color("darkkhaki")
    for (sx=[-1,1]) translate([sx*sup_x, 0, 0])
        difference() {
            translate([0,0, plate_top]) cylinder(h=-plate_top, d=sup_D);    // pedestal do plate (z=plate_top) ao eixo do magneto (z=0)
            rotate([0,90,0]) cylinder(h=sup_D+10, d=can_OD+1, center=true); // cradle = carcaça do magneto (cilindro invertido corta o topo)
        }
// rev AC/AD: berços do PREPOL — 2 pedestais (centro do anel + extremo upstream) + CINTAS
// + batente axial. rev AD (feedback Marcelo): o clamp API 17D NAO e' caminho de carga.
pp_sad_x = [pp_z, pp_z - pp_L*0.42];        // pedestais: centro do anel + perto do hub upstream
module prepol_saddle() color("darkkhaki")
    for (px = pp_sad_x) translate([px, 0, 0]) difference() {
        translate([0,0, plate_top]) cylinder(h=-plate_top, d=120);
        rotate([0,90,0]) cylinder(h=130, d=pp_OD+2*pp_shell+1, center=true);
    }
// CINTAS do prepol (fixacao casca<->berco; parafusadas) + BATENTE axial (shear key no plate)
module prepol_straps() color("saddlebrown") {
    for (px = pp_sad_x) translate([px, 0, 0]) rotate([0,90,0]) difference() {
        cylinder(h=36, d=pp_OD+2*pp_shell+14, center=true);
        cylinder(h=40, d=pp_OD+2*pp_shell+2,  center=true);
        translate([(pp_OD+2*pp_shell)/2,0,0]) cube([pp_OD, pp_OD+20, 46], center=true); // so arco superior
    }
    // batente axial (shear key): bloco soldado ao plate encostado na face -x da cinta central
    translate([pp_z - 24, 0, plate_top + 20]) cube([12, 100, 40], center=true);
}
// rev AD: 4 STRUTS estruturais casca-prepol <-> carcaça do magneto (corpo rigido; reagem os
// 251 N axiais + momento do trecho em balanço; DEFINEM o gap — o clamp de -310 vira junta
// interna de oficina). Colar no extremo +x da casca (r~90) -> pads na end cover -X (r~110).
module prepol_struts() {
    x0 = pp_z + pp_L/2 + 12;          // face +x da casca do prepol
    x1 = -(can_L/2 + 60);             // face -x da end cover do magneto
    color("darkkhaki") translate([x0, 0, 0]) rotate([0,90,0])
        difference() { cylinder(h=16, d=pp_OD+2*pp_shell+26, center=true);
                       cylinder(h=20, d=pp_OD+2*pp_shell+1,  center=true); }   // COLAR no prepol
    for (i=[0:3]) {
        a = 45 + i*90;                 // 45/135/225/315 (livres da sela e do raceway)
        // rev AE (21/09/2026): era hull() dos 2 cilindros extremos. O importCSG do FreeCAD
        // NAO suporta hull() -> o recompute falhava e o STEP saia vazio (o depositado em
        // 09/jul era, por isso, a geometria de 02/jul). Trocado por amostragem do caminho:
        // N cilindros interpolados entre os extremos. Forma/volume equivalentes.
        color("darkkhaki") for (t = [0 : 1/N_SWEEP : 1])
            translate([x0 + (x1-x0)*t,
                       cos(a)*(95 + 20*t),
                       sin(a)*(95 + 20*t)]) rotate([0,90,0])
                cylinder(h=8, d=24, center=true);
        color("gold") translate([x1-6, cos(a)*115, sin(a)*115]) rotate([0,90,0])
            cylinder(h=12, d=34, center=true);     // pad aparafusado na end cover (M12 x4, repr.)
    }
}

// ----- frame / skid no leito marinho -----
module frame() color("dimgray") {
    yc = (fr_Yp - fr_Yn)/2;   // centro Y do frame (deslocado p/ -Y por causa da extensao do dummy)
    wY = fr_Yp + fr_Yn;       // largura Y total (assimetrica)
    translate([0,yc,-fr_H/2]) cube([fr_L, wY, mud_t], center=true);                                   // mudmat
    for (sx=[-1,1], py=[fr_Yp-post/2, -(fr_Yn-post/2)]) translate([sx*(fr_L/2-post/2), py, 0]) cube([post,post,fr_H], center=true); // POSTES SHS120 (rev H)
    for (py=[fr_Yp-beam/2, -(fr_Yn-beam/2)], sz=[-1,1]) translate([0, py, sz*(fr_H/2-beam/2)]) cube([fr_L,beam,beam], center=true); // vigas long.
    for (sx=[-1,1]) translate([sx*(fr_L/2-beam/2),yc,fr_H/2-beam/2]) cube([beam,wY,beam], center=true);                    // vigas transv. topo
    for (sx=[-1,1]) translate([sx*(fr_L/2-40),fr_Yp-30,-fr_H/2+mud_t/2+40]) cube([40,80,60], center=true);                 // anodos (+Y)
    for (sx=[-1,1]) translate([sx*(fr_L/2-beam),yc,fr_H/2]) rotate([90,0,0]) cylinder(h=wY*0.5,d=24,center=true);          // icamento ROV
}

// ----- canister de eletronica EM PÉ, base no PLATE, ao lado do magneto; recuperavel por ROV -----
module elec_canister()
    translate([0, elec_y, elec_zbase + elec_L/2 + explode]) {
        color("seagreen") difference() { cylinder(h=elec_L, d=elec_OD, center=true); cylinder(h=elec_L-2*elec_wall, d=elec_OD-2*elec_wall, center=true);}  // vaso 1-atm (colapso 689bar)
        // cold-plate de Cu/Al acoplado a parede (caminho termico ao mar) — fontes RFPA/GPA/DC-DC montam aqui
        color([0.72,0.45,0.20]) translate([0,0,0]) difference(){ cylinder(h=elec_L-2*elec_wall-10, d=elec_OD-2*elec_wall-2, center=true); cylinder(h=elec_L, d=elec_OD-2*elec_wall-14, center=true);}
        color("teal") translate([0,0,-elec_L/2-15]) cylinder(h=15, d=elec_OD*0.8, center=false);   // flange de base (interface da docking)
        color("mediumaquamarine") translate([0,0,elec_L/2]) cylinder(h=45, d1=elec_OD*0.55, d2=elec_OD*0.85, center=false);     // funil de pouso ROV (topo)
        color("gold") translate([0,0,elec_L/2+45]) rotate([0,90,0]) cylinder(h=elec_OD*0.6, d=18, center=true);      // handle ROV
        // ===== INTERFACE DE CONEXAO SO PELA BASE (desce/acopla na docking base) =====
        zb = -elec_L/2 - 15;                                                       // face inferior do flange
        color("mediumspringgreen") translate([0,0, zb-90]) difference(){           // funil de re-entry (captura o post)
            cylinder(h=90, d1=post_D+72, d2=post_D+14);
            translate([0,0,-1]) cylinder(h=92, d1=post_D+56, d2=post_D+4); }
        color("deepskyblue") translate([0,0, zb-6-stab_t/2]) difference(){         // stab plate MACHO (no modulo)
            cylinder(h=stab_t, d=stab_OD, center=true);
            cylinder(h=stab_t+2, d=post_D+10, center=true); }
        for (i=[0:3]) rotate([0,0,90*i]) color("dodgerblue")                        // pinos wet-mate (power/sinal/fibra)
            translate([stab_OD*0.3,0, zb-6-stab_t-14]) cylinder(h=18, d=12);
        for (sx=[-1,1]) color("khaki") translate([sx*pin_pcd/2, 0, zb-55]) difference(){ // buchas dos guide pins
            cylinder(h=58, d=pin_D+16); translate([0,0,-1]) cylinder(h=60, d=pin_D+4); }
    }

// ----- DOCKING BASE (receiver baseplate fixa no skid; equivalente ao SCMMB) -----
module docking_base() color("dimgray")
    translate([0, elec_y, plate_top + dock_H/2]) cylinder(h=dock_H, d=dock_OD, center=true);

// ----- GUIDE POST central (alinhamento grosso) + ponta conica + mandril de trava -----
module guide_post() color("orangered")
    translate([0, elec_y, dock_top]) {
        cylinder(h=post_H*0.72, d=post_D);
        translate([0,0,post_H*0.72]) cylinder(h=post_H*0.28, d1=post_D, d2=post_D*0.4);   // ponta conica
    }

// ----- 2 GUIDE PINS (alinhamento fino / anti-rotacao) -----
module guide_pins() color("yellow")
    for (sx=[-1,1]) translate([sx*pin_pcd/2, elec_y, dock_top]) cylinder(h=pin_H, d1=pin_D, d2=pin_D*0.55);

// ----- STAB PLATE FEMEA (receptaculo na base): furo central p/ post + 4 receptaculos wet-mate -----
module stab_female() color("blueviolet")
    translate([0, elec_y, dock_top + stab_t/2]) difference(){
        cylinder(h=stab_t, d=stab_OD, center=true);
        cylinder(h=stab_t+2, d=post_D+10, center=true);                                                  // passagem do post
        for (i=[0:3]) rotate([0,0,90*i]) translate([stab_OD*0.3,0,0]) cylinder(h=stab_t+2, d=16, center=true); // receptaculos
    }

// ----- conexoes pela BASE: BLOCO/raceway que CONTORNA (saddle) a carcaça do magneto -> docking base + penetrador + flying lead -----
chase_top = dock_top;        // topo do bloco RENTE a parte cinza (topo da docking base) — nao invade o flange roxo/stab
module connections() {
    yb0 = 0; yb1 = elec_y;   // da carcaça do magneto ate a docking base
    // BLOCO/raceway com SADDLE: contorna o shape cilindrico da carcaça (subtrai can_OD) ate a docking base
    color("olivedrab") difference() {
        translate([0, (yb0+yb1)/2, (plate_top + chase_top)/2])
            cube([100, yb1-yb0, chase_top-plate_top], center=true);
        rotate([0,90,0]) cylinder(h=130, d=can_OD+0.5, center=true);   // SADDLE = OD da carcaça do magneto (contorno colado)
    }
    color("navy")      translate([fx, elec_y, plate_top - 20]) rotate([0,90,0]) cylinder(h=fr_L*0.8, d=22, center=true); // flying lead -> SCM/topside (sai da docking base; rev AC: centrado no frame)
}

// ----- PASSAGENS DE CABO (norma): penetradores FILTRADOS 360° (canister<->magneto) + wet-mate ROV-mate (umbilical->docking) -----
// API 17F §7.5 / ISO 13628-8 (wet-mate hibrido SIIS L2/3); penetrador FILTRADO pi/L + continuidade de blindagem 360°
// (EMC PROJETO_RUIDO_EMC §3.4; telas aterradas em 1 ponta). RF coax NAO passa pelo wet-mate (fica magneto-side).
module cable_passages() {
    // (A) ROTA POR BAIXO DO SADDLE (rev F): conduítes saem da BASE do canister de eletrônica (via
    // docking), correm rente ao plate SOB o raceway/saddle e sobem p/ 4 penetradores FILTRADOS na
    // BARRIGA da carcaça (coax Tx | coax Rx | alim/blank LNA | grad+shim). Saddle SOLDADO à carcaça.
    zc = plate_top + 14;                                             // cota dos conduítes (sob o saddle)
    xoff = [-33, -11, 11, 33];
    for (i=[0:3]) {
        color("royalblue") translate([xoff[i], elec_y/2, zc])        // trecho horizontal (docking -> carcaça)
            rotate([90,0,0]) cylinder(h=elec_y, d=13, center=true);
        color("royalblue") translate([xoff[i], 0, (zc - can_OD/2)/2])  // riser até a barriga da carcaça
            cylinder(h=can_OD/2 + zc + 1, d=13, center=true);
        // penetrador filtrado (pi/L) c/ BOSS de reforço soldado (ASME area-replacement — ver vessel-openings)
        color("silver")    translate([xoff[i], 0, -can_OD/2 - 4]) cylinder(h=14, d=44);   // boss/backshell 360°
        color("steelblue") translate([xoff[i], 0, -can_OD/2 - 16]) cylinder(h=14, d=15);  // corpo do penetrador
    }
    // (B) PAINEL ROV EM MASTRO CURTO (rev N) — ISO 13628-8 §4.3.1 pede >=1,5 m do leito ("should"=
    //     guideline p/ lama/thruster wash). DESVIO JUSTIFICADO: envelope de lançamento do RSV (LARS/
    //     pendulo) veta mastro alto; mudmat firme (pre-sal carbonatico, datasheet R3); na aplicacao
    //     final (modulo de choke da ANM) a altura e atendida pela arvore. Painel a ~0,75 m do leito.
    //     Interfaces normatizadas: wet-mates c/ FUNIL-GUIA (§12.15/MQC), bucket torque = rotary
    //     docking §12.9 (latch do canister), HOT STAB TIPO A §12.10 (69 MPa) c/ tampa anti-detritos,
    //     grab bar §4.3.1 + moldura de PROTEÇÃO contra impacto do ROV.
    mx = fx + fr_L/2 - post/2 - 170;             // mastro na viga do topo, ao lado do pilar +X/+Y (rev AC: frame shiftado fx)
    my = fr_Yp - post/2;
    mtop = 560;                                  // mastro CURTO (rev N): painel a ~0,75 m do leito (desvio justificado)
    // MASTRO SHS 60x5 (rev O): só vê carga de ROV (~2 kN grabber/impacto -> sigma ~32 MPa << 237);
    // 120 era desproporcional (herança do pilar de içamento). Base c/ 2 gussets na viga do topo.
    color("dimgray") translate([mx, my, (fr_H/2 + mtop)/2])
        cube([60, 60, mtop - fr_H/2], center=true);
    color("dimgray") for (sx=[-1,1]) translate([mx + sx*45, my, fr_H/2 + 40])
        rotate([0,sx*35,0]) cube([12, 60, 110], center=true);                             // gussets
    translate([mx, my + 30 + 10, mtop - 70]) {                                            // PAINEL (face +Y)
        color("slategray") cube([170, 14, 120], center=true);
        wmcol = ["gold", "gold", "deepskyblue"];
        for (i=[0:2]) translate([(i-1)*50, 8, 28]) {
            color("silver")   rotate([-90,0,0]) cylinder(h=14, d1=44, d2=30);             // FUNIL-guia
            color(wmcol[i])   translate([0,14,0]) rotate([-90,0,0]) cylinder(h=24, d=18); // receptaculo
        }
        color("orangered") translate([-50, 10, -30]) rotate([-90,0,0]) difference() {
            cylinder(h=24, d=42); translate([0,0,8]) cube([18,18,22], center=true); }     // bucket §12.9
        color("mediumseagreen") translate([4, 10, -30]) rotate([-90,0,0]) {
            cylinder(h=14, d1=36, d2=26); translate([0,0,10]) cylinder(h=12, d=22); }     // hot stab A §12.10
        color("darkorange") translate([52, 10, -30]) rotate([-90,0,0]) cylinder(h=10, d=30); // tampa dummy do stab (estacionada)
        color("gold") translate([0, 26, 74]) rotate([0,90,0]) cylinder(h=170, d=14, center=true);   // grab bar sup.
        color("gold") translate([0, 26, -74]) rotate([0,90,0]) cylinder(h=170, d=14, center=true);  // grab bar inf. (§4.3.1)
        color("dimgray") for (sx=[-1,1]) translate([sx*95, 12, 0])
            cube([12, 36, 150], center=true);                                             // moldura anti-impacto
        color("whitesmoke") translate([0, 8, -2]) cube([120, 4, 26], center=true);        // placa ID (camera)
    }
    // DUTO DE CABOS: desce o MASTRO inteiro ate o nivel do plate (fechado), depois sob o plate ao dock
    color([0.35,0.38,0.42]) translate([mx + 30 + 14, my, (mtop - 120 + plate_top)/2])
        cube([28, 28, mtop - 120 - plate_top], center=true);
    cz = plate_top - 16;
    color("navy") translate([mx, (my+elec_y)/2, cz]) rotate([90,0,0]) cylinder(h=my-elec_y, d=20, center=true);
    color("navy") translate([mx/2, elec_y, cz]) rotate([0,90,0]) cylinder(h=mx, d=20, center=true);
    color("navy") translate([0, elec_y, (cz+plate_top+8)/2]) cylinder(h=plate_top+8-cz, d=20, center=false);
}

// ----- BOBINA DE SENSING GRADIOMÉTRICA (figura-8) — cancelamento ATIVO de EMI -----
// Projeto físico (sensing_coil.py + emi-couple): laço ORTOGONAL/figura-8 FORA do escudo, normal ⊥ eixo
// Rx (X) -> k≈0,0017 (NÃO rouba NMR); banda-larga (R_amort ~2Ω/Q15); área ~28 cm²; capta a MESMA EMI
// ambiente (ρ→1) e alimenta o CANAL DE REFERÊNCIA (cable schedule MR07) p/ subtração (−97%).
sens_D = 60; sens_tube = 3; sens_gap = 10;   // 2 laços Ø60, tubo 3mm, gap 10mm (figura-8)
// rev P: bobina de sensing pertence ao MÓDULO DO MEDIDOR (não ao frame!) — monta no PLATE.
// rev Q (robustez subsea): laços ENCAPSULADOS em bloco de PU grau-marinho (potting a vácuo, sem
// vazios -> imune a 689 bar; resiste a impacto/ROV; RF-TRANSPARENTE — aço vetado p/ antena);
// pedestal PEEK (G10 absorve água em imersão longa); jumper MR07 = par MOLDADO em PU (prática
// de molded harness subsea). Qualificação: teste HIPERBÁRICO no FAT (17S §8.3).
// CABEAMENTO MR07: par blindado desce o pedestal → conduíte no plate → junta-se aos conduítes
// sob o saddle → penetrador dedicado na barriga da carcaça (canal de referência do Rx).
sens_x = -160;                                // no plate, livre dos berços (±100 Ø160) e das tampas (±190)
sens_yp = -180;                               // borda -Y do plate (afastado do bore; ambiente)
sens_zp = plate_top + 58;                     // laços a ~58 mm do plate (pedestal G10)
module sensing_coil_g() {
    translate([sens_x, sens_yp, sens_zp]) {
        // 2 laços contra-enrolados no plano XY (normal Z ⊥ eixo Rx X) — dipolo líquido cancela
        color("aqua") for (sx=[-1,1]) translate([sx*(sens_D/2+sens_gap/2),0,0])
            difference() {
                cylinder(h=sens_tube, d=sens_D+sens_tube, center=true);
                cylinder(h=sens_tube+2, d=sens_D-sens_tube, center=true);
            }
        color("aqua") rotate([0,90,0]) cylinder(h=sens_gap+sens_tube, d=sens_tube, center=true); // crossover
        // BLOCO DE POTTING PU (rev Q): encapsula a figura-8 (sólido, sem vazios; arestas raiadas)
        // rev AE (21/09/2026): era hull() de 2 cilindros z iguais em x=+-dx. Para esse caso o
        // hull e EXATAMENTE 2 cilindros + 1 cuboide ligando-os -> substituicao sem perda.
        // (motivo: importCSG do FreeCAD nao suporta hull(); ver nota nos struts)
        color([0.15,0.15,0.18,0.55]) {
            for (sx=[-1,1]) translate([sx*(sens_D/2+sens_gap/2),0,0])
                cylinder(h=sens_tube+14, d=sens_D+sens_tube+18, center=true);
            cube([sens_D+sens_gap, sens_D+sens_tube+18, sens_tube+14], center=true);
        }
        // PEDESTAL PEEK (rev Q; dielétrico, não absorve água) parafusado ao plate
        color("tan") translate([0, 0, (plate_top - sens_zp)/2])
            cylinder(h=sens_zp - plate_top, d=30, center=true);
        color("tan") translate([0, 0, plate_top - sens_zp + 4]) cylinder(h=8, d=76, center=true); // base
    }
    // CABEAMENTO MR07 (rev P): par blindado desce o pedestal, corre em conduíte raso SOBRE o plate
    // até x=0/y=0 e entra no 5º penetrador (dedicado) na barriga da carcaça, junto aos demais
    color("teal") translate([sens_x, sens_yp, (plate_top + sens_zp)/2 - 8])
        cylinder(h=sens_zp - plate_top - 16, d=12, center=true);                    // jumper PU moldado (descida)
    color("teal") translate([sens_x, sens_yp/2, plate_top + 6])
        rotate([90,0,0]) cylinder(h=-sens_yp, d=12, center=true);                   // jumper PU no conduíte (-Y -> 0)
    color("teal") translate([sens_x/2, 0, plate_top + 6])
        rotate([0,90,0]) cylinder(h=-sens_x, d=12, center=true);                    // jumper PU no conduíte (x -> 0)
    color("silver") translate([-80, 0, -can_OD/2 - 4]) cylinder(h=14, d=32);        // 5º penetrador MR07 (boss; x=-80: livre do boss de -33)
    color("teal") translate([-80, 0, (plate_top + 6 - can_OD/2 - 4)/2])
        cylinder(h=-can_OD/2 - 4 - plate_top - 6, d=8, center=true);                // riser conduíte -> 5º penetrador (rev AA: altura corrigida — antes plungava ~360mm p/ baixo do plate/frame)
}

// ----- FABRICAÇÃO/ACESSO (REVISAO_FABRICACAO_2026 §4) -----
// END COVERS parafusadas no canister do magneto (acesso AXIAL ao cartucho de bobinas; O-ring duplo).
// Tune/match na face -X do cartucho: remove SÓ a cover -X p/ trimar Ct/Cm (shield montado — ezyMRI p.32).
// t=60 mm: tampa PLANA a P_proj=1034 bar (Roark engastada; vessel-openings). Alternativa: torisférica t~22.
module end_covers() for (sx=[-1,1]) translate([sx*(can_L/2+30), 0, 0]) {
    color("firebrick") rotate([0,90,0]) difference() {
        cylinder(h=60, d=can_OD+24, center=true);                       // tampa flangeada t=60 (FEM/Roark)
        cylinder(h=64, d=liner_OD+6, center=true);                      // passagem do spool
    }
    color("gold") for (i=[0:11]) rotate([i*30,0,0])                     // 12 parafusos M24 (represent.)
        translate([0, 0, can_OD/2+8]) rotate([0,90,0]) cylinder(h=68, d=10, center=true);
}
module tune_box() color("crimson")                                      // caixa tune/match (face -X do cartucho)
    translate([-(can_L/2+16), 0, -(liner_OD/2+22)]) cube([18, 46, 30], center=true);
// CORDÕES DE SOLDA saddle/raceway <-> carcaça do magneto (rev F: "saddle soldado ao magneto")
module weld_beads() color("peru") for (sx=[-1,1]) difference() {
    translate([sx*50, 0, 0]) rotate([0,90,0]) difference() {
        cylinder(h=7, d=can_OD+7, center=true);
        cylinder(h=9, d=can_OD+0.5, center=true);
    }
    translate([0, 0, 320]) cube([700, 700, 640], center=true);          // só o arco inferior
    translate([0, -350, 0]) cube([700, 700, 700], center=true);         // só o lado +Y (contato do raceway)
}
// CINTAS dos berços (fixação carcaça<->berço; parafusadas)
module saddle_straps() color("saddlebrown") for (sx=[-1,1]) translate([sx*sup_x, 0, 0])
    rotate([0,90,0]) difference() {
        cylinder(h=40, d=can_OD+16, center=true);
        cylinder(h=44, d=can_OD+2,  center=true);
        translate([can_OD/2,0,0]) cube([can_OD, can_OD+20, 50], center=true);  // só o arco superior
    }
// PLACA DE MARCAÇÃO API 6A / RP 17S §5.11 (tag, RWP, T-rating, S/N, IP, direção de fluxo)
module marking_plate() color("whitesmoke")            // presa à face interna do poste -X/-Y
    translate([fr_L/2-beam-4, -fr_Yn+beam/2, 40]) cube([6, 180, 110], center=true);

// ----- IÇAMENTO (rev G): 4 PADEYES nos cantos superiores (sling 4 pontas; ver frame-lift FEM) -----
module lift_padeyes() color("goldenrod") for (sx=[-1,1], py=[fr_Yp-post/2, -(fr_Yn-post/2)])
    translate([sx*(fr_L/2-post/2), py, fr_H/2+40]) difference() {
        union() {
            rotate([90,0,0]) cylinder(h=20, d=110, center=true);       // olhal
            translate([0,0,-45]) cube([110, 20, 60], center=true);     // alma soldada à viga
        }
        rotate([90,0,0]) cylinder(h=24, d=48, center=true);            // furo da manilha
    }

// ----- BASE DO DUMMY (rev AA — feedback Marcelo): espelho da docking base da eletronica, -----
// do OUTRO lado do magneto (-Y), na MESMA linha (x=0) e mesma cota. Receiver baseplate + guide
// post (guia central do dummy) + guide pins + stab femea (wet-mate estacionado). Plate alargado
// simetricamente p/ cobri-la. A tampa dummy pousa ACASALADA aqui, capeando o wet-mate.
dummy_y = -(elec_y + dummy_ext);                // rev AB: AFASTADO do magneto (lado -Y estendido); mesma folga p/ parede que a eletronica
module dummy_dock() {
    color("dimgray")   translate([0, dummy_y, plate_top + dock_H/2]) cylinder(h=dock_H, d=dock_OD, center=true); // receiver baseplate
    color("orangered") translate([0, dummy_y, dock_top]) {                                                       // guide post (guia do dummy)
        cylinder(h=post_H*0.72, d=post_D);
        translate([0,0,post_H*0.72]) cylinder(h=post_H*0.28, d1=post_D, d2=post_D*0.4);                          // ponta conica
    }
    color("yellow") for (sx=[-1,1]) translate([sx*pin_pcd/2, dummy_y, dock_top]) cylinder(h=pin_H, d1=pin_D, d2=pin_D*0.55); // guide pins
    color("blueviolet") translate([0, dummy_y, dock_top + stab_t/2]) difference(){                              // stab femea (wet-mate estacionado)
        cylinder(h=stab_t, d=stab_OD, center=true);
        cylinder(h=stab_t+2, d=post_D+10, center=true);
        for (i=[0:3]) rotate([0,0,90*i]) translate([stab_OD*0.3,0,0]) cylinder(h=stab_t+2, d=16, center=true);  // receptaculos
    }
}

// ----- DUMMY STAB (rev AB): PROTETOR-cego ACASALADO na base do dummy (-Y), capeando o wet-mate -----
// Suportes/coldre no pilar REMOVIDOS (feedback Marcelo). Ø AUMENTADO p/ cobrir tambem os guide pins:
// cavidades internas vestem o wet-mate (Ø60 guide post + Ø160 stab/receptáculos) + 2 FUROS passantes
// que recebem os guide pins (guias amarelos @ PCD 170). Alça no topo = interface ROV.
dummy_cap_D = 230;                                                      // cobre stab central + os 2 guide pins (< docking Ø240)
module dummy_stab() translate([0, dummy_y, dock_top + explode_d]) {
    color("darkorange") difference() {
        cylinder(h=330, d=dummy_cap_D);                                // CORPO protetor (maior)
        translate([0,0,-1]) cylinder(h=46,  d=160);                    // encaixe: stab/receptáculos (folga p/ stab Ø150)
        translate([0,0,-1]) cylinder(h=171, d=60);                     // encaixe: guide post central
        for (sx=[-1,1]) translate([sx*pin_pcd/2, 0, -1])               // FUROS p/ os guide pins (guias amarelos)
            cylinder(h=110, d=pin_D+7);
    }
    color("gold") translate([0, 0, 342]) rotate([0,90,0]) cylinder(h=110, d=16, center=true); // alça ROV
    color("gold") for (sx=[-1,1]) translate([sx*40, 0, 332]) cylinder(h=20, d=10, center=true);
}

// ===== assembly =====
// PARÂMETROS DE VISUALIZAÇÃO (Window -> Customizer no OpenSCAD; F5 p/ preview):
//   explode = separa o canister de eletrônica da base (0 = assentado p/ STEP)
//   corte   = 1 corta o conjunto no plano XZ (vê TODOS os componentes internos: pilha, magneto, liner)
module part(g) { if ((foco == "tudo" || foco == g) && !(sem_estrutura && g == "frame")) children(); }

module assembly_all() {
    part("modulo_fluxo") flow_module();    // magneto+spool+pilha(RF/escudo/gradiente)+PREPOL (rev AC) DEITADO
    part("frame") plate();          // PLATE de base abaixo do magneto (estendido p/ prepol)
    part("berco") saddles();        // berços do magneto sobre o plate
    part("berco") prepol_saddle();  // rev AC/AD: 2 berços do prepol
    part("berco") prepol_straps();  // rev AD: cintas + batente axial (251 N)
    part("berco") prepol_struts();  // rev AD: struts casca<->carcaça (corpo rígido; fixa o gap)
    // JANELA ROV (rev F): corredor VERTICAL LIVRE p/ descida do canister (guia->pins->wet-mate);
    // recorte Ø dock_OD+60 só ACIMA do dock (mudmat intacto); reforço = mão-francesa (doc).
    part("frame") difference() {
        translate([fx, 0, 0]) frame();   // skid (rev AC: shift fx — cresceu p/ -X c/ o prepol)
        translate([0, elec_y, -150]) cylinder(h=1200, d=dock_OD+60);
    }
    part("eletronica") elec_canister();  // eletronica EM PÉ, AO LADO do magneto, conexao SO pela base (recuperavel ROV)
    part("dock") docking_base();   // receiver baseplate sob o canister (SCMMB)
    part("dock") guide_post();     // guide post central (alinhamento grosso + mandril/trava)
    part("dock") guide_pins();     // 2 guide pins (alinhamento fino / anti-rotacao)
    part("dock") stab_female();    // stab plate femea (receptaculo wet-mate na base)
    part("conexoes") connections();    // harness por BAIXO do skid + raceway + flying lead
    part("conexoes") cable_passages(); // conduítes sob o saddle + penetradores c/ boss + wet-mate (API 17F/ISO 13628-8)
    part("sensing") sensing_coil_g(); // bobina de sensing gradiométrica (figura-8 ⊥ Rx) — canal ref. MR07
    part("tampas") end_covers();     // tampas parafusadas t60 = acesso AXIAL ao cartucho de bobinas (tune/match)
    part("tampas") tune_box();       // caixa tune/match na face -X do cartucho
    part("berco") saddle_straps();  // cintas de fixação carcaça<->berços
    part("dummy") dummy_dock();     // base do dummy (espelho da docking base, lado -Y do magneto)
    part("dummy") dummy_stab();     // DUMMY STAB (estaciona ACASALADO na base do dummy — prática Teledyne ODI)
    part("frame") translate([fx,0,0]) marking_plate();  // placa de marcação API 6A / RP 17S §5.11
    part("berco") weld_beads();     // cordões saddle<->carcaça (raceway SOLDADO ao magneto)
    part("frame") translate([fx,0,0]) lift_padeyes();   // 4 padeyes de içamento (DNV-ST-E273; frame-lift)
}

if (corte)
    difference() {
        assembly_all();
        translate([0, -1300, 0]) cube([2600, 2600, 2000], center=true);  // corte no plano XZ (y<0)
    }
else
    assembly_all();
