#Version 7
#BeginDescription
Version 1.0   15.04.2004   th@hsb-systems.de
erzeugt Sperrflächen über allen Bauteilen und/oder Fenstern und gibt die Flächen aller Öffnungen,
Stäbe und Zwischenräume aus

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents

 int nLunit = 4; // architectural (only used for beam length, others depend on hsb_settings)
int nPrec = 2; // precision (only used for beam length, others depend on hsb_settings)


U(4,"mm");
String arSYN[]={T("No"), T("Yes")};
String arSType[] = {T("Beams"), T("Openings"),T("Beams") + " + " + T("Openings")};
PropString sType(0,arSType,"Type",2);
PropString sCreateNN(1,arSYN,"create NoNail Area",1);
PropString sShowAreas(2,arSYN,"show areas",1);
String sTxtAllignment[] = {T("Screen"), T("Element")};
PropString sDisplayDir(3,sTxtAllignment,"Display",0);
int arNZn[] = {1,2,3,4,5,-1,-2,-3,-4,-5};
PropInt nZn(0,arNZn,T("Zone"));
PropInt nColor (1,11,T("Color"));

if (_bOnInsert){

showDialog();
//   _Pt0 = getPoint ();
   _Element.append(getElement(T("Select element")));
	Element el = _Element[0];
	Vector3d vx, vy, vz;
	vx = el.coordSys().vecX();
	vy = el.coordSys().vecY();
	_Pt0 = _Element[0].coordSys().ptOrg();// - vx * U(200) - vy * U(200);
   return;
}

if (_Element.length() <= 0) return

if (nColor > 255 || nColor < 0) nColor.set(11);
int nDisplayDir = _kDevice;
if ( sTxtAllignment[0] == sDisplayDir) {
	nDisplayDir = _kDeviceX;
}

Element el = _Element[0];


Vector3d vx, vy, vz;
vx = el.coordSys().vecX();
vy = el.coordSys().vecY();
vz = el.coordSys().vecZ();
Point3d p0 = el.coordSys().ptOrg();

Beam bm[] = _Element[0].beam();
Opening op[] = _Element[0].opening();

double dAreaBrutto = el.plEnvelope().area()/(U(1000)*U(1000));
double dAreaNetto = dAreaBrutto ;
double dAreaInsulate = dAreaBrutto ;
double dAreaBeams;
Plane pnEl (p0,vz);

PLine plNNBeams[0];
PLine plNNOpenings[0];
PLine plAll[0];

assignToElementGroup(el,TRUE,0,'E');

	//Area of Beams
	for (int i = 0 ; i < bm.length(); i++) {
		Body bdBm = bm[i].envelopeBody();
		PlaneProfile prof0 = bdBm.extractContactFaceInPlane(pnEl,U(200));
		plNNBeams = prof0.allRings();	
		if(sCreateNN == arSYN[1] && (sType == arSType[0] || sType == arSType[2])){
			ElemNoNail elemNN(nZn,plNNBeams [0]);
			el.addTool(elemNN);
		}
		plAll.append(plNNBeams[0]);
	}

for (int i = 0 ; i < plAll.length(); i++) {
	dAreaBeams = dAreaBeams + plAll[i].area()/(U(1000)*U(1000));
}

	//Area of Openings
	for (int i = 0 ; i < op.length(); i++) {
		plNNOpenings.append(op[i].plShape());	
		if(sCreateNN == arSYN[1] && (sType == arSType[1] || sType == arSType[2])){
			ElemNoNail elemNN(nZn,plNNOpenings[plNNOpenings.length()-1]);
			el.addTool(elemNN);
		}
		plAll.append(plNNOpenings[plNNOpenings.length()-1]);
	}


for (int i = 0 ; i < plNNOpenings.length(); i++) {
	dAreaNetto = dAreaNetto - plNNOpenings[i].area()/(U(1000)*U(1000));
}
for (int i = 0 ; i < plAll.length(); i++) {
	dAreaInsulate = dAreaInsulate - plAll[i].area()/(U(1000)*U(1000));
}

if (sShowAreas == arSYN[1]) {
	Display dpPlan(nColor);
	String sValue;
	dpPlan.addViewDirection(vy);
	dpPlan.dimStyle("Alouette");
	//dp.addViewDirection(vz);
	//dpPlan.draw(T("Areas of element") + " " + el.number(),_Pt0, -vx, vz, 1,0,nDisplayDir );
	//sValue.formatUnit(dAreaBrutto,2,2);
	//dpPlan.draw(T("brutto") + ": " + sValue + "m²",_Pt0 - vx * U(800) - vz * U(100), -vx, vz, -1,0,nDisplayDir );
	//sValue.formatUnit(dAreaNetto,2,2);
	//dpPlan.draw(T("netto") + ": " + sValue + "m²",_Pt0 - vx * U(800) - vz * U(200), -vx, vz, -1,0,nDisplayDir );
	sValue.formatUnit(dAreaInsulate,2,2);
	dpPlan.draw(T("insulation") + ": " + sValue + "m²",_Pt0 - vx * U(0)  - vz * U(0),_XW, _YW, 2,-3,nDisplayDir );
//dpPlan.draw(T("insulation") + ": " + sValue + "m²",_Pt0 - vx * U(0)  - vz * U(0), -vx, vz, 2,-3,nDisplayDir );

}
//set some outputs
setCompareKey(el.number() + el.code());
dxaout("ElementAreaNR", el.number());
dxaout("ElementAreaCODE", el.code());
dxaout("ElementAreaNet", dAreaNetto );
dxaout("ElementAreaBrut", dAreaBrutto);
dxaout("ElementAreaIns", dAreaInsulate) ;
dxaout("ElementAreaBeams", dAreaBeams) ;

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
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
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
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
,`!0`4`%`!0`4`/_9
`


#End
