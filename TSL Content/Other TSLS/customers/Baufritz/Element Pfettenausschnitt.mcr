#Version 6
#BeginDescription
Version 1.02   29.03.2004   th@hsb-systems.de
   zusätzliche Einfräsungen in allen Stäben des Elements, welche parallel zu Hauptrichtung des Elements liegen
Version 1.0 vom 08.12.2003
   erzeugt in Abhängigkeit einer Pfette einen Plattenausschnitt in Zone -1 


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#BeginContents
// © 2003 Thorsten Huck hsb-Systems gmbh
U(1,"mm");
PropDouble d0(0,U(15),T("horizontaler Abstand"));
PropDouble d1(1,U(15),T("vertikaler Abstand"));
PropDouble d2(2,U(0),T("longitudinaler Abstand"));
PropDouble d3(3,U(20),T("Abstand") + " " + T("Sparren") + " " + T("Ausklinkung"));
PropDouble d4(4,U(12),T("Breite") + " "  + T("Sparren") + " " + T("Ausklinkung"));
PropDouble d5(5,U(120),T("Länge") + " "   + T("Sparren") + " " + T("Ausklinkung"));

if (_bOnInsert) {
	showDialog();
	_Beam.append(getBeam(T("Pfette wählen:")));
	_Map.setEntity("Pfettenausschnitt",_Beam[0]);
	String sMsgTxt;
	sMsgTxt = T("Element(e) wählen") + "," + T("<ENTER> um fortzufahren");
	while (1) {
   		PrEntity ssE(sMsgTxt,Element());
    		if (ssE.go()==_kOk) {
			Entity ents[0]; 
			ents = ssE.set();
			for (int i=0; i<ents.length(); i++) 	_Element.append( (Element)ents[i]);
			
    		}
    		else {// no proper selection
    			break; // out of infinite while
		}
    	}
	
	if (_Element.length()<=0) {
		eraseInstance();
		return;
	}
}

// erase entity if no element available
if (_Element.length()<1) {
	eraseEntity();
	return;
}

Point3d p0 = _Element[0].zone(-1).ptOrg();	p0.vis(2);

Vector3d vx,vy,vz, vyw;
vx = _Element[0].coordSys().vecX();		vx.vis(p0,1);
vy = _Element[0].coordSys().vecY();		vy.vis(p0,3);
vz = _Element[0].coordSys().vecZ();		vz.vis(p0,150);

// find beam with the map which has being set onInsert
Entity ent;
Beam bm;
if (_Map.hasEntity("Pfettenausschnitt")!=TRUE)
	return;
ent = _Map.getEntity("Pfettenausschnitt");
bm = (Beam)ent;
_Pt0 = bm.ptCen();

//define beamcut for sheetings
BeamCut bc(bm.ptCen(), bm.vecX(), bm.vecY(), bm.vecZ(), 
        bm.solidLength() + 2 * d2, bm.dD(bm.vecY()) + d0 * 2, bm.dD(bm.vecZ()) + d1 * 2,0,0,0); 
bc.excludeMachineForCNC(_kAnyMachine);

// define  rafter cutout
Plane pnEl(p0, vz);
Plane pnWorld(_PtW, _ZW);
int nFactor = 1;
if (p0.Z() > (p0 + vy * U(10)).Z()) nFactor = -1;
vyw = nFactor * vy.projectVector(pnWorld);
vyw.normalize(); 	vyw.vis(p0,4);
Line lnPlateHor(bm.ptCen() + 0.5 * bm.dD(_ZW) * _ZW, bm.vecD(vyw));
Line lnPlateVer(bm.ptCen() - 0.5 * bm.dD(vyw) * vyw, bm.vecD(_ZW));

Point3d pO = lnPlateHor.intersect(pnEl,0) + nFactor * vy * d3;	pO.vis(2);
Point3d pU = lnPlateVer.intersect(pnEl,0) - nFactor * vy * d3;	pU.vis(2);

BeamCut bcO, bcU;
bcU = BeamCut(pO,  bm.vecX(), vy, vz, bm.solidLength(),d5,d4,0,1,1);
bcO = BeamCut(pU,  bm.vecX(), vy, vz, bm.solidLength(),d5,d4,0,-1,1); 
for (int j = 0; j < _Element.length(); j++) {
	Sheet arSheet[0];
	arSheet = _Element[j].sheet();
	for (int i = 0; i < arSheet.length(); i++) {
		if (arSheet[i].myZoneIndex() == -1) arSheet[i].addTool(bc);
	}
	//find all rafter like oriented beams
	_Beam = _Element[j].beam();
	for (int i = 0; i < _Beam.length(); i++)
		if (_Beam[i].vecX().isParallelTo(vy)){
			_Beam[i].addTool(bcU);
			_Beam[i].addTool(bcO);
		}
}

Display dp(3);
dp.textHeight(U(80));
dp.draw(_ThisInst.scriptName(), _Pt0 + bm.vecY() * bm.dD(bm.vecY()), _XW, _YW,0,0);


#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0```0`!``#__@`N26YT96PH4BD@2E!%1R!,:6)R87)Y
M+"!V97)S:6]N(%LQ+C4Q+C$R+C0T70#_VP!#`%`W/$8\,E!&049:55!?>,B"
M>&YN>/6ON9'(________________________________________________
M____VP!#`55:6GAI>.N"@NO_____________________________________
M____________________________________Q`&B```!!0$!`0$!`0``````
M`````0(#!`4&!P@)"@L0``(!`P,"!`,%!00$```!?0$"`P`$$042(3%!!A-1
M80<B<10R@9&A""-"L<$54M'P)#-B<H()"A87&!D:)28G*"DJ-#4V-S@Y.D-$
M149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@X2%AH>(B8J2DY25EI>8
MF9JBHZ2EIJ>HJ:JRL[2UMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KAXN/DY>;G
MZ.GJ\?+S]/7V]_CY^@$``P$!`0$!`0$!`0````````$"`P0%!@<("0H+$0`"
M`0($!`,$!P4$!``!`G<``0(#$00%(3$&$D%1!V%Q$R(R@0@40I&AL<$)(S-2
M\!5B<M$*%B0TX27Q%Q@9&B8G*"DJ-38W.#DZ0T1%1D=(24I35%565UA96F-D
M969G:&EJ<W1U=G=X>7J"@X2%AH>(B8J2DY25EI>8F9JBHZ2EIJ>HJ:JRL[2U
MMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KBX^3EYN?HZ>KR\_3U]O?X^?K_P``1
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`"JI9
M@JC)-`%N&U"_-)R?3TIV,W+L6:9(4`(S!5+,<`4`5)KHGY8^!Z^M*Y:CW*U(
ML*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`)(86E/'`'4FBPF[%Z.)(A\HY]3UJC-NX^
M@04`1S3+$.>2>@%%QI7*,DKRGYCQZ#I4FB5AE`PH`*`"@`H`*`"@`H`*`"@`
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
MJF?P@7:YQ!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%*
MY_U[?A_*NB'PC(JH`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`);;_7K^/\JF?P@7:YQ!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`%*Y_U[?A_*NB'PC(JH`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`);;_7K^/\JF?P@7:YQ!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`%*Y_U[?A_*NB'PC(JH`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`);;_7K^/\JF?P@7:YQ!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%*Y_U[?A_*NB'PC(JH`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`);;_7K^/\JF?P@7:YQ!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%*Y_U[?A_*NB'P
MC(JH`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`);;_7K^/\
MJF?P@7:YQ!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%*
MY_U[?A_*NB'PC(JH`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`);;_7K^/\JF?P@7:YQ!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`%*Y_U[?A_*NB'PC(JH`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`);;_7K^/\JF?P@7:YQ!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`%*Y_U[?A_*NB'PC(JH`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`);;_7K^/\JF?P@7:YQ!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%*Y_U[?A_*NB'PC(JH`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`);;_7K^/\JF?P@7:YQ!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%*Y_U[?A_*NB'P
MC(JH`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`);;_7K^/\
MJF?P@7:YQ!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%*
MY_U[?A_*NB'PC(JH`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`);;_7K^/\JF?P@7:YQ!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`%*Y_U[?A_*NB'PC(JH`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`);;_7K^/\JF?P@7:YQ!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`%*Y_U[?A_*NB'PC(JH`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`);;_7K^/\JF?P@7:YQ!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%*Y_U[?A_*NB'PC(JH`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`);;_7K^/\JF?P@7:YQ!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%*Y_U[?A_*NB'P
MC(JH`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`);;_7K^/\
MJF?P@7:YQ!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%*
MY_U[?A_*NB'PC(JH`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`'QOY;AL9Q2:NK`3?:_P#8_7_ZU9^S\P#[7_L?K_\`6H]GY@'VO_8_7_ZU
M'L_,`^U_['Z__6H]GY@'VO\`V/U_^M1[/S`/M?\`L?K_`/6H]GY@'VO_`&/U
M_P#K4>S\P#[7_L?K_P#6H]GY@'VO_8_7_P"M1[/S`/M?^Q^O_P!:CV?F`?:_
M]C]?_K4>S\P#[7_L?K_]:CV?F`?:_P#8_7_ZU'L_,`^U_P"Q^O\`]:CV?F`?
M:_\`8_7_`.M1[/S`/M?^Q^O_`-:CV?F`?:_]C]?_`*U'L_,`^U_['Z__`%J/
M9^8!]K_V/U_^M1[/S`/M?^Q^O_UJ/9^8!]K_`-C]?_K4>S\P#[7_`+'Z_P#U
MJ/9^8$,C^8Y;&,UHE96`93`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
-*`"@`H`*`"@`H`#_V0*`
`



#End
