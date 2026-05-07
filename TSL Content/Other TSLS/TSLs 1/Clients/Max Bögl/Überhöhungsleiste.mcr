#Version 7
#BeginDescription
Version 1.41   08.06.2004  th@hsb-systems
   Bemassungausrichtung korrigiert
   Fingerfräse / Unifräse zur Mehrfachauswahl hinzugefügt
Version 1.3   07.06.2004  th@hsb-systems
   Auswahl mehrerer Bauteile möglich. Die Bauteile müssen in der gleichen Achse liegen
Version 1.2   07.06.2004  th@hsb-systems
   HH-Übergabe verbessert
Version 1.1   28.05.2004  th@hsb-systems
   Auswahl Werkzeug ergänzt
Version 1.0





#End
#Type O
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
//Version: 1.0
//Datum: 04.06.03
// © 2003 Thorsten Huck hsb-Systems gmbh


PropDouble dFmax(0,4, "f max [mm]");
//PropDouble dLaenge(1,1, "Länge [m]");
PropDouble dHstrich(2,15, "Grundhöhe [mm]");
PropDouble dXA(3,1, "erstes Feld [m]");
PropDouble dXE(4,1, "letztes Feld [m]");
PropDouble dXX(5,1, "Feldlänge [m]");
String arSTyp[] = {T("Blatt"), T("Universalfräse"), T("vertikale Fingerfräse"), T("Fingerfräse")};
PropString sTyp (0,arSTyp, T("Werkzeug"));

if (_bOnInsert){
	showDialog();
	String sMsgTxt;
	sMsgTxt = T("select beam(s)") + "," + T("<ENTER> to continue");	
	while (1) {//
   		PrEntity ssE(sMsgTxt,Beam());
    		if (ssE.go()==_kOk) {
				Entity ents[0]; 
				ents = ssE.set();
				for (int i=0; i<ents.length(); i++) 	_Beam.append( (Beam)ents[i]);
    		}//end if
    		else {// no proper selection
    			break; // out of infinite while
			}//end else
    }// end while
}

if (_Beam.length() <= 0) {eraseInstance(); return;}

U(1,"mm");
Beam bm[0];
bm = _YW.filterBeamsPerpendicularSort(_Beam);



_Pt0 = bm[0].ptCen();
Vector3d vx = bm[0].ptCen()-bm[bm.length()-1].ptCen() ;

vx.normalize();
if (!vx.isCodirectionalTo(_XW)) vx = -vx;
vx.vis(_Pt0,3);

//Vector3d vx = bm[0].vecX();
Vector3d vy = bm[0].vecY();
Vector3d vz = bm[0].vecZ();
double ddy,ddz;
ddy = bm[0].dD(vy);
ddz = bm[0].dD(vz);

int nBm =bm.length();

//ermittle Abstand zu Bezugspunkt
double dDist[0];
for ( int i = 0; i < nBm; i++) {
	Vector3d vDist (bm[i].ptCen() - _Pt0);
	if (vDist.isCodirectionalTo(vx))
		dDist.append (-vDist.length());
	else	
		dDist.append (vDist.length());	
	
}

//Sortiere nach Position
Beam tempBeam;
double tempDist;
for (int i=0; i<nBm; i++) {
	for (int j=0; j<bm.length()-1; j++) {
		if (dDist[j] < dDist[j+1]) {
			tempBeam = bm[j+1];
			tempDist=dDist[j+1];
			bm[j+1] = bm[j];
			dDist[j+1] = dDist[j];
			bm[j] = tempBeam;
			dDist[j]=tempDist;
		}
  	 }

}

if (_bOnDebug) for ( int i = 0; i < bm.length(); i++) bm[i].setColor(i);

//get start, middle and end point
Point3d p0,p1,pM;
p0 = bm[0].ptCen() - vx * bm[0].solidLength() * 0.5 
	- vy * 0.5 * bm[0].dD(vy) ;
p0.vis(0);
p1 = bm[nBm-1].ptCen() + vx * bm[nBm-1].solidLength() * 0.5
	- vy * 0.5 * bm[0].dD(vy) ;;
p1.vis(1);
pM = ((p0 + vx* dXA*U(1000,"mm")) + (p1 - vx* dXE*U(1000,"mm"))) / 2;
pM.vis(150);

//get total length in meter
double dLaenge = Vector3d(p0-p1).length()/1000;

//set display and dim
Display dp(2);
DimLine dl2(p0 - vy * ddy * 3, vx, vy);
Dim dim2(dl2,"<>","(<>)",3);
dp.dimStyle("SOFI35");
dim2.append(p0);

//define points along the track of beams
Point3d px[0];
px.append(p0);
px.append(p0 + vx * dXA*U(1000,"mm"));
dim2.append(px[1]);
double dMaxL = Vector3d(pM - px[1]).length();
int iNumL = dMaxL / (dXX * U(1000,"mm"));

for (int i = 1; i<=iNumL;i++) {
	px.append(px[1] + vx * i * dXX * U(1000,"mm"));
	dim2.append(px[px.length()-1]);
	px[i].vis(i);
}

px.append(pM);
dim2.append(pM);

Point3d ppE;
ppE = p1 - vx * dXE * U(1000,"mm");

dMaxL = Vector3d(pM - ppE).length();
int iNumR = dMaxL / (dXX * U(1000,"mm"));
for (int i = iNumR; i >= 1;i--) {
	px.append(ppE - vx * i * dXX * U(1000,"mm")  );
	dim2.append(px[px.length()-1]);
	//px[i+iNumL].vis(i);
}
//px.append(p1 - vx * dXE * U(1000,"mm"));
dim2.append(px[px.length()-1]);
px.append(ppE);
px.append(p1);
ppE.vis(2);
dim2.append(ppE);
dim2.append(p1);
dp.draw(dim2);

double dXm[0];
double dFx[0];
double dHx[0];
Point3d pp0[0];
for (int i = 0; i<px.length();i++) {
	dXm.append(Vector3d(p0 - px[i]).length()/1000);
	dFx.append(dFmax * 4 * dXm[i] / dLaenge * ( 1 - dXm[i] / dLaenge));
	U(1,"mm");
	dHx.append((dFx[i]  + dHstrich)/1000);
	dp.draw(dHx[i]*10,px[i]+vy * ddy * 2,vy,-vx,1,0);
	PLine pl0 (px[i]+vy * ddy *1.1 , px[i]+vy * dHx[i] * 1.1);
	dp.color(1);
	dp.draw(pl0);
	dp.color(2);
	pp0.append( px[i] + vy * dHx[i]) ;
	pp0[i].vis(i);
}

if (sTyp == arSTyp[0]) {
// do as beamcut
	for (int i = 0; i<pp0.length()-1;i++) {
		Vector3d vBc0 = pp0[i+1] - pp0[i];
		double dBcLength = vBc0.length()*1.5;
		vBc0.normalize();
		vBc0.vis(pp0[i],i);
	
		if (dBcLength > 0){
			BeamCut bc0(pp0[i], vz,vBc0, vBc0.crossProduct(vz),
				ddz,dBcLength, ddy,0,1,-1);
			for (int j=0; j < nBm; j++)
				bm[j].addTool(bc0);
		}
	}
}
// do with profile
else{
	PLine plFp(vz);
	plFp.addVertex(p0 + 2* vy * bm[0].dD(vy));
	for (int i = 0; i<px.length();i++) {
		plFp.addVertex(pp0[i]);
	}
	plFp.addVertex(p1 + 2* vy * bm[0].dD(vy));
	
	plFp.close();
	plFp.vis(2);
	FreeProfile fp0(plFp,p0 + vy * bm[0].dD(vy));
	if (sTyp == arSTyp[1]) fp0.setCncMode(_kUniversalMill);
	else if (sTyp == arSTyp[2]) fp0.setCncMode(_kVerticalFingerMill);
	else  fp0.setCncMode(_kFingerMill);
	for (int j=0; j < nBm; j++)
		bm[j].addTool(fp0);
}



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
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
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
MC\N*`)J`,^<;9GR1US0!"7';F@!I<GVH`;0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0!)'/)$NU&P,YZ4`*UQ*QR9&_`X_E0!&26.6))]30`E`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
-0`4`%`!0`4`%``#_V10`
`


#End
