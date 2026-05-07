#Version 7
#BeginDescription
Version 1.5   30.11.2005   hs@hsbcad.de
   -Bohrungen im aufrechten Balken auf Durchmesser 40 erhöht
Version 1.4   11.11.2005   hs@hsbcad.de
   -Diameter angepasst (halbiert)
Version 1.3   08.11.2005   hs@hsbcad.de
   -Balken mit _bOnInsert einfangen
   -Dialogbox anzeigen, um Durchmesser der Stange verstellen zu können
# Version 1.2   Datum: 29.10.2003   Author: TH
erzeugt Firstabhängung
Auswahl: Pfette 1 wählen, <ENTER>, Pfette 2 wählen, optional Stütze wählen, <ENTER>






#End
#Type X
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 5
#KeyWords 
#BeginContents
U(1,"mm");
double RaGS=U(8);
double RaBohr=U(9);
PropDouble dDia (0, U(18), T("Diameter"));

if (_bOnInsert){
	_Beam.append(getBeam(T("Select first plate")));
	_Beam.append(getBeam(T("Select second plate")));
	
	PrEntity ssE(T("select additional beam (optional)"), Beam());
  		if (ssE.go() ){
			Entity ents[0];
			ents = ssE.set(); 
			for (int i=0; i<ents.length(); i++){
				Beam bm = (Beam)ents[i];		
				_Beam.append(bm);
				break;
			}
		}
}

_PtMax.visualize(3);
_PtMin.visualize(30);

_Beam[0].ptCen();
_Beam[1].ptCen();

Vector3d vx=_PtMin-_PtMax;
vx.normalize();

Point3d pdr1,pdr2,ps1,ps2;
pdr1=_PtMin+vx*(_Beam0.dH()*0.5+U(25));
pdr2=_PtMax-vx*(_Beam1.dH()*0.5+U(25));
ps1=_PtMin-vx*(_Beam0.dH()*0.5);
ps2=_PtMax+vx*(_Beam1.dH()*0.5);
double dLGS=Vector3d (pdr1-pdr2).length();
vx.vis(_PtMax,2);
pdr1.visualize(30);
pdr2.visualize(30);
ps1.visualize(30);
ps2.visualize(30);

Drill dr0(pdr1,pdr2,dDia/2);
Drill dr1(ps1,-vx.normal(), U(157),U(20));
Drill dr2(ps2,vx.normal(), U(157),U(20));
MetalPart GS(pdr1,pdr2,dDia/2);
_Beam0.addTool(dr0);
_Beam1.addTool(dr0);

if (_Beam.length() > 2){
	_Beam2.addTool(dr1);
	_Beam2.addTool(dr2);
}

Hardware( T("Scheibe"), T("Beilagscheibe"), T("Beilagscheibe") +  " A16", U(18), U(55), 2, T("verzinkt"), " ");
Hardware( T("Mutter"), T("Mutter"), T("Mutter") + "M16", U("0.0000"), U(16), 2, "verzinkt", " ");
Hardware( T("Bolzen"), T("Gewindestange"), T("Gewindestange") + " M16", dLGS, U(16), 1, T("verzinkt"), " ");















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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"2@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`&B1?I2YD.S'`@]"*8@H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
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
$0`#_V0,"
`




#End
