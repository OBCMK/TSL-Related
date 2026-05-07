#Version 7
#BeginDescription
Version 1.4   24.03.2006   hs@hsbcad.de
   -assign to beam group if there is no element
Version 1.3   14.02.2006   hs@hsbcad.de
   -text shown only in 3dmodel
Version 1.2   14.02.2006   hs@hsbcad.de
   -minor revision
Version 1.1   08.02.2006   hs@hsbcad.de
   -bigger selection of plates
Version 1.0   20.01.2006   hs@hsbcad.de
   -inserts Alpine Plates on rafters
   -satellite for 'CH-Split rafters'





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
setExecutionLoops(1);	
//basics and props
U(1, "mm");

double dArPlateLength[] = {U(276), U(350), U(368), U(322), U(322), U(350), U(350), U(250), U(200), U(200), U(150)};
double dArPlateHeight[] = {U(153), U(186), U(81), U(117), U(189), U(158), U(132), U(158), U(80), U(132), U(67)};
double dArPlateThick[] = {U(1), U(1), U(1), U(1), U(1), U(1), U(1), U(1), U(1), U(1), U(1)};

String sArPlateTag[] = {T("5153"), T("P186"), T("7081"), T("6117"), T("6189"), T("158/350"), T("132/350"), T("K158"), T("H80"), T("H132"), T("F67")};
String sArPlate[] = {T("276x153"), T("350x186"), T("368x81"), T("322x117"), T("322x189"), T("350x158"), T("350x132"), T("250x158"), T("200x80"), T("200x132"), T("150x67")};
PropString sPlate (0, sArPlate, T("Alpine Plate"));
int nPlate = sArPlate.find(sPlate);

PropString sDimStyle (1, _DimStyles, T("Dimstyle"));
PropInt nColor (0,171,T("Color"));

//get entities
Beam bmRight = _Beam0;

if (!bmRight.bIsValid())
	eraseInstance();

setDependencyOnBeamLength(bmRight);

//left or right plate
int nRight;
if (_Map.hasInt("nRight"))
	nRight = _Map.getInt("nRight"); 

//get vectors
Vector3d vx, vy, vz;
vx = bmRight.vecX(); 
if (vx.dotProduct(_ZW) < 0)
	vx = -vx;
vx.vis(bmRight.ptCen(), 1);

vz = bmRight.vecZ();
if (vz.dotProduct(_ZW) < 0)
	vz = -vz;
vz.vis(bmRight.ptCen(), 3);

vy = vx.crossProduct(vz);
vy.vis(bmRight.ptCen(), 150);

//get beam section
double dH = bmRight.dD(vz);
double dW = bmRight.dD(vy);

//Quantity
int nQty = 1;

//display
Display dpbd(nColor);
Display dp(nColor);
dp.dimStyle(sDimStyle);

Point3d ptInsert;

if (nRight){
	ptInsert = _Pt0 + (dW/2 + dArPlateThick[nPlate]/2) * vy; ptInsert.vis(2);
	Body bd (ptInsert, vx, vy, vz, dArPlateLength[nPlate], dArPlateThick[nPlate], dArPlateHeight[nPlate], 0, 0, 0);
	dpbd.draw(bd);
	
	//hardware
	Hardware( "Alpine Plate", "Alpine Plate: " + sArPlate[nPlate], sArPlateTag[nPlate], dArPlateLength[nPlate], 0, nQty, T("Steel"), 0);

	//setCompareKey
	setCompareKey(sArPlate[nPlate]);
	
	/*// get Grippoints
	if (_PtG.length() < 1)
		_PtG.append(ptInsert + U(130) * vx.normal() + U(50) * vy.normal());*/
		
	//get Grippoints
	if (!_Map.hasInt("Done")){
		int nPtG = _PtG.length(); 
		_Map.setInt("_PtG.length", nPtG);
	}

	int nPtG = _Map.getInt("_PtG.length");
	
	_Map.setInt("Done", 1);
	if (_PtG.length() == nPtG){
		_PtG.append(ptInsert + U(130) * vx.normal() + U(50) * vy.normal());
	}

	PLine pl1 (ptInsert, _PtG[nPtG]);
	
	// show text
	dp.addHideDirection(_ZW);
	dp.addHideDirection(_XW);
	dp.addHideDirection(_YW);
	dp.addHideDirection(-_ZW);
	dp.addHideDirection(-_XW);
	dp.addHideDirection(-_YW);
	int nChange = 1;
	
	_PtG[nPtG].vis(1);
	if ((_PtG[nPtG] - ptInsert).dotProduct(_XW) < 0)  //vzE.crossProduct(vy)
		nChange = -1;
		
	dp.draw (sArPlateTag[nPlate], _PtG[nPtG], _XW, _YW, nChange, 0, _kDeviceX); 
		
	dp.draw(pl1);
	
}

if (!nRight){
	ptInsert = _Pt0 - (dW/2 + dArPlateThick[nPlate]/2) * vy; ptInsert.vis(2);
	Body bd (ptInsert, vx, vy, vz, dArPlateLength[nPlate], dArPlateThick[nPlate], dArPlateHeight[nPlate], 0, 0, 0);
	dpbd.draw(bd);
	
	//hardware
	Hardware( "Alpine Plate", "Alpine Plate: " + sArPlate[nPlate], sArPlateTag[nPlate], dArPlateLength[nPlate], 0, nQty, T("Steel"), 0);

	//setCompareKey
	setCompareKey(sArPlate[nPlate]);
	
	/*// get Grippoints
	if (_PtG.length() < 1)
		_PtG.append(ptInsert + U(130) * vx.normal() - U(50) * vy.normal());*/
	
		//get Grippoints
	if (!_Map.hasInt("Done")){
		int nPtG = _PtG.length(); 
		_Map.setInt("_PtG.length", nPtG);
	}

	int nPtG = _Map.getInt("_PtG.length");
		
	_Map.setInt("Done", 1);
	if (_PtG.length() == nPtG){
		_PtG.append(ptInsert + U(130) * vx.normal() - U(50) * vy.normal());
	}
		
	PLine pl1 (ptInsert, _PtG[0]);
	
	// show text
	dp.addHideDirection(_ZW);
	dp.addHideDirection(_XW);
	dp.addHideDirection(_YW);
	dp.addHideDirection(-_ZW);
	dp.addHideDirection(-_XW);
	dp.addHideDirection(-_YW);
	int nChange = 1;
	
	_PtG[nPtG].vis(1);
	if ((_PtG[nPtG] - ptInsert).dotProduct(_XW) < 0)  //vzE.crossProduct(vy)
		nChange = -1;
		
	dp.draw (sArPlateTag[nPlate], _PtG[nPtG], _XW, _YW, nChange, 0, _kDeviceX); 
		
	dp.draw(pl1);
	
}
	
/*ptInsert.vis(2);
Body bd (ptInsert, vx, -vbmy, vz, dArPlateLength[nPlate], dArPlateThick[nPlate], dArPlateHeight[nPlate], 0, 0, 0);
dpbd.draw(bd);*/

//Assign
Element el;
el = _Beam0.element();
if (el.bIsValid()){
	assignToElementGroup(el, TRUE, 0, 'E');
	exportWithElementDxa(el);
	Map mapSub;
	mapSub.setString("Name", "Alpine Plate");
	mapSub.setInt("Qty", nQty);
	mapSub.setDouble("Width", dArPlateThick[nPlate]);
	mapSub.setDouble("Length", dArPlateLength[nPlate]); 
	mapSub.setDouble("Height", dArPlateHeight[nPlate]); 
	mapSub.setString("Mat", T("Steel"));
	mapSub.setString("Grade", "");
	mapSub.setString("Info", "");
	mapSub.setString("Volume", "");
	mapSub.setString("Profile", "");
	mapSub.setString("Label", "");
	mapSub.setString("Sublabel", "");
	mapSub.setString("Type", "Alpine Plate" + sArPlateTag[nPlate]);
}
else
	assignToGroups(bmRight);

//export dxa
dxaout("hsbgrade", "");
dxaout("hsbprofile", "");
dxaout("hsbmaterial", T("Steel"));
dxaout("hsblabel", "");
dxaout("hsbsublabel", "");
dxaout("hsbsublabel2", "");
dxaout("hsbbeamcode", "");
dxaout("hsbtype", "Alpine Plate" + sArPlateTag[nPlate]);
dxaout("hsbinformation", "");
dxaout("hsbname", "Alpine Plate");
dxaout("hsbposnumandtext", _ThisInst.posnum());
dxaout("hsblayer", "");
dxaout("hsbhsbId", "");
dxaout("hsbmodule", "");
dxaout("hsbquantity", nQty);

if (_bOnDebug){
	Display dpDebug(-1);
	Beam bmDebug = bmRight;

	dpDebug.color(40);

	dpDebug.color(32);	
	Body bdDebug = bmDebug.realBody();
	dpDebug.draw(bdDebug);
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
M"`'P`>`#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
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
0`*`"@!"*``&@!:`%H`#_V;Q@
`





#End
