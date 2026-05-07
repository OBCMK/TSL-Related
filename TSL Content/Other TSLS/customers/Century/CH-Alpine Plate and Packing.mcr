#Version 7
#BeginDescription
Version 1.7   06.01.2006   hs@hsbcad.de
   -minor revision
Version 1.6   05.01.2006   hs@hsbcad.de
   -make plate moveable
   -change settings for angled load bearing walls
Version 1.5   15.12.2005   hs@hsbcad.de
   -change settings for angled beams
Version 1.4   14.12.2005   hs@hsbcad.de
   -export to dxa
Version 1.3   12.12.2005   hs@hsbcad.de
   -make two plates on first and last beam
Version 1.2   01.12.2005   hs@hsbcad.de
   -assign to element/beam
   -make tags
Version 1.1   29.11.2005   hs@hsbcad.de
   -stretches bridges to plates
   -creating packers
Version 1.0   23.11.2005   hs@hsbcad.de
   -inserts Alpine Plates on beam
   -satellite for 'CH-ED8 Split Joists'




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 1
#MinorVersion 7
#KeyWords 
#BeginContents
//setExecutionLoops(2);	
//basics and props
U(1, "mm");

double dArPlateLength[] = {U(276), U(350)};
double dArPlateHeight[] = {U(153), U(186)};
double dArPlateThick[] = {U(1), U(1)};

double dPLength = U(300);
double dPHeight = U(219);
double dArPWidth[] = {U(38), U(30)};
PropDouble dPWidth (0, dArPWidth, T("Packerwidth"));

String sArPlateTag[] = {T("5153"), T("P186")};
String sArPlate[] = {T("276x153"), T("350x186")};
PropString sPlate (0, sArPlate, T("Alpine Plate"));
int nPlate = sArPlate.find(sPlate);

PropString sDimStyle (1, _DimStyles, T("Dimstyle"));
PropInt nColor (0,171,T("Color"));

PropString sGrade(2,T(" "),T("Enter Timber Grade"));

//beam number in element
int z;
if (_Map.hasInt("z"))
	z = _Map.getInt("z");

//get entities
Beam bmRight = _Beam0;

Element el = _Element0;

setDependencyOnBeamLength(bmRight);

Beam bmBridges;
if (_Map.hasEntity("Bridging"+z)){
	Entity ent;
	ent = _Map.getEntity("Bridging"+z);
	bmBridges = ((Beam)ent);
	setDependencyOnBeamLength(bmBridges);
}

Beam bmLeft[1];
if (_Map.hasEntity("Large"+z)){
	Entity ent;
	ent = _Map.getEntity("Large"+z);
	bmLeft[0] = ((Beam)ent);
}
else{
	Entity ent;
	ent = _Map.getEntity("Normal"+z);
	bmLeft[0] = ((Beam)ent);
}

//if beam is first or last beam
String sType;
if (_Map.hasString("First Beam"+z))
	sType = _Map.getString("First Beam"+z);
if (_Map.hasString("Last Beam"+z))
	sType = _Map.getString("Last Beam"+z);
	
//is beam a 'detail', 'large' or a 'normal' beam
String sType1;
if (_Map.hasString("Type"))
	sType1 = _Map.getString("Type");

//Mode Wall or Mid Span
int nMode;
if (_Map.hasInt("nMode"))
	nMode = _Map.getInt("nMode");

//create packers	
int nPack;
if (_Map.hasInt("nPack"+z))
	nPack = _Map.getInt("nPack"+z);

//Vectors and CoordSys
Vector3d vx, vy, vz, vBridg, vbmy;
vx = _X0; vx.normal(); 
/*if(vx.dotProduct(bmLeft[0].ptCen() - _Beam0.ptCen()) < 0){
	vx = -vx; 
}*/
vx.vis(_Pt0, 1);
vy = -_YU; vy.normal(); 
vz = _ZW; vz.normal();

//make _Pt0 not moveable
/*_Pt0 = _Beam0.ptCen() + _Beam0.solidLength()/2 * vx;*/ _Pt0.vis(3);

//Vector in direction to bmBridges
if (_Map.hasVector3d("vDir"))
	vBridg = _Map.getVector3d("vDir");
//if (vBridg.dotProduct(bmRight.ptCen() - bmBridges.ptCen()) > 0)
//	vBridg = -vy;

vBridg.vis(_Pt0, 2);
vz.vis(_Pt0, 150);
vy.vis(_Pt0, 3);

vbmy = vx.crossProduct(vz);
if (vbmy.dotProduct(vBridg) < 0)
	vbmy = -vbmy;
vbmy.normal(); vbmy.vis(_Pt0,1);

//angle calculations for moving plates and beams if angled load bearing walls
double dAng = vBridg.angleTo(vbmy);
Vector3d vy1 = vbmy;
if(vy1.dotProduct(vy) < 0)
	vy1 = -vbmy;
 
//display
Display dpbd(nColor);
Display dp(nColor);
dp.dimStyle(sDimStyle);

//Quantity
int nQty = 1;

//make packer
Plane pnCut (_Pt0, vx);

Beam bmPacker[0];

//direction of vDir with vLine of Master
if (nPack && sType1 != "Detail"+z){
	
	if (!_Map.hasInt("bOnCreate")){

		//Points for beam creation
		Line lnCreate (bmRight.ptCen(), vx);
		Point3d ptCreate = lnCreate.intersect(pnCut, U(0)); ptCreate.vis(1);
		Beam bmPacker1;					
		bmPacker1.dbCreate(ptCreate - (bmRight.dD(vbmy)/2) * vy1, vx, vy1, vz, dPLength, dPWidth, dPHeight, -1, -1, 0);
		_Map.setEntity("Packer", bmPacker1);
	}
	_Map.setInt("bOnCreate", 1);

	Entity ent;
	ent = _Map.getEntity("Packer");
	bmPacker.append((Beam)ent);
	double dDelta = dPWidth - bmPacker[0].dD(vy1);
	Vector3d vTrans = -dDelta * 0.5 * vy1;
	bmPacker[0].setD(vy1, dPWidth);
	bmPacker[0].transformBy(vTrans);
	Line lnCreate (bmRight.ptCen(), vx);
	Point3d ptCreate = lnCreate.intersect(pnCut, U(0)); ptCreate.vis(1);
	if (_Map.hasInt("nPacker"+z)){
		bmPacker[0].setColor(55);
		bmPacker[0].setHsbId(53335);
		bmPacker[0].setGrade(sGrade);
	}
	bmPacker[0].assignToElementGroup(el, TRUE, 0, 'Z');
}

Point3d ptInsert;	
Point3d ptInsert1;

//Hardware Alpine Plate
//check if bmLeft is wider than bmRight and Packer
if (!vy.isCodirectionalTo(vBridg)){
	//if (nPack && sType != "Last Beam"){
	if (nPack){
		if ((bmRight.dD(vy1) + dPWidth) < bmLeft[0].dD(vy1))
			ptInsert = _Pt0 + (-bmRight.dD(vbmy)/2 + bmLeft[0].dD(vbmy) + U(0.5)) * vbmy;
		else
			ptInsert = _Pt0 + (bmRight.dD(vbmy)/2 + dPWidth  + U(0.5)) * vbmy;
	}
	else{
		if (bmRight.dD(vy1) < bmLeft[0].dD(vy1))
			ptInsert = _Pt0 + (-bmRight.dD(vbmy)/2 + bmLeft[0].dD(vbmy) + U(0.5)) * vbmy;
		else
			ptInsert = _Pt0 + (bmRight.dD(vbmy)/2 + U(0.5)) * vbmy;
	}
	
}
else
	ptInsert = _Pt0 + (bmRight.dD(vbmy)/2 + U(0.5)) * vbmy;


ptInsert.vis(2);
Body bd (ptInsert, vx, -vbmy, vz, dArPlateLength[nPlate], dArPlateThick[nPlate], dArPlateHeight[nPlate], 0, 0, 0);
dpbd.draw(bd);

if (sType == "Last Beam"){
	if (vy.isCodirectionalTo(vBridg)){
		if (nPack){
			if ((bmRight.dD(vbmy) + dPWidth) < bmLeft[0].dD(vbmy))
				ptInsert1 = _Pt0 - (-bmRight.dD(vbmy)/2 + bmLeft[0].dD(vbmy) + U(0.5)) * vbmy;
			else
				ptInsert1 = _Pt0 - (bmRight.dD(vbmy)/2 + dPWidth  + U(0.5)) * vbmy;
		}
		else{
			if (bmRight.dD(vy1) < bmLeft[0].dD(vy1))
				ptInsert1 = _Pt0 - (-bmRight.dD(vbmy)/2 + bmLeft[0].dD(vbmy) + U(0.5)) * vbmy;
			else
				ptInsert1 = _Pt0 - (bmRight.dD(vbmy)/2 + U(0.5)) * vbmy;
		}
	
	}
	else
		ptInsert1 = _Pt0 - (bmRight.dD(vbmy)/2 + U(0.5)) * vbmy;
	
	ptInsert1.vis(2);
	
	Body bd1 (ptInsert1, vx, -vbmy, vz, dArPlateLength[nPlate], dArPlateThick[nPlate], dArPlateHeight[nPlate], 0, 0, 0);
	dpbd.draw(bd1);
	
	nQty = 2;
}

if (sType == "First Beam"){
	if (vy.isCodirectionalTo(vBridg)){
		if (nPack){
			if ((bmRight.dD(vbmy) + dPWidth) < bmLeft[0].dD(vbmy))
				ptInsert1 = _Pt0 - (-bmRight.dD(vbmy)/2 + bmLeft[0].dD(vbmy) + U(0.5)) * vbmy;
			else
				ptInsert1 = _Pt0 - (bmRight.dD(vbmy)/2 + dPWidth  + U(0.5)) * vbmy;
		}
		else{
			if (bmRight.dD(vy1) < bmLeft[0].dD(vy1))
				ptInsert1 = _Pt0 - (-bmRight.dD(vbmy)/2 + bmLeft[0].dD(vbmy) + U(0.5)) * vbmy;
			else
				ptInsert1 = _Pt0 - (bmRight.dD(vbmy)/2 + U(0.5)) * vbmy;
		}
	
	}
	else
		ptInsert1 = _Pt0 - (bmRight.dD(vbmy)/2 + U(0.5)) * vbmy;
	
	ptInsert1.vis(2);
	
	Body bd1 (ptInsert1, vx, -vbmy, vz, dArPlateLength[nPlate], dArPlateThick[nPlate], dArPlateHeight[nPlate], 0, 0, 0);
	dpbd.draw(bd1);
	
	nQty = 2;
}
	
Cut ct (ptInsert + U(0.5) * vbmy, -vbmy);
bmBridges.addTool(ct, 1);

/*Cut ct1 (_Pt0, vx);
bmPacker[0].addTool(ct1, 1);
bmLeft[0].addTool(ct1, 1);

Cut ct2 (_Pt0, -vx);
bmRight.addTool(ct2, 1);*/

//hardware
Hardware( "Alpine Plate", "Alpine Plate: " + sArPlate[nPlate], sArPlateTag[nPlate], dArPlateLength[nPlate], 0, nQty, T("Steel"), 0);

//setCompareKey
setCompareKey(sArPlate[nPlate]);

//Assign
Element el1;
el1 = _Beam0.element();
if (el.bIsValid()){
	assignToElementGroup(el1, TRUE, 0, 'E');
	exportWithElementDxa(el1);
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

//get Grippoints
//_PtG.setLength(1);
if (!_Map.hasInt("Done")){
	int nPtG = _PtG.length(); 
	_Map.setInt("_PtG.length", nPtG);
}

int nPtG = _Map.getInt("_PtG.length");

_Map.setInt("Done", 1);
if (_PtG.length() == nPtG){
	_PtG.append(ptInsert + U(130) * vx.normal() + U(50) * vbmy.normal());
}


//Flag
PLine pl1 (_PtG[nPtG] , ptInsert);

// show text
int nChange = 1;
dp.addViewDirection(_ZW);

if ((_PtG[nPtG] - ptInsert).dotProduct(_XW) < 0)  //vzE.crossProduct(vy)
	nChange = -1;
	
dp.draw (sArPlateTag[nPlate], _PtG[nPtG], _XW, _YW, nChange, 0, _kDeviceX); 
		
dp.draw(pl1);

if (sType == "Last Beam"){
	if (_PtG.length() == nPtG +1)
		_PtG.append(ptInsert + U(130) * vx.normal() - U(100) * vbmy.normal());
		
	//Flag
	PLine pl2 (_PtG[nPtG + 1] , ptInsert1);
	
	// show text
	int nChange1 = 1;

	if ((_PtG[nPtG + 1] - ptInsert1).dotProduct(_XW) < 0)  //vzE.crossProduct(vy)
		nChange1 = -1;
	
	dp.draw (sArPlateTag[nPlate], _PtG[nPtG + 1], _XW, _YW, nChange1, 0, _kDeviceX); 
		
	dp.draw(pl2);
}

if (sType == "First Beam"){
	if (_PtG.length() == nPtG +1)
		_PtG.append(ptInsert + U(130) * vx.normal() - U(100) * vbmy.normal());
		
	//Flag
	PLine pl2 (_PtG[nPtG + 1] , ptInsert1);
	
	// show text
	int nChange1 = 1;

	if ((_PtG[nPtG + 1] - ptInsert1).dotProduct(_XW) < 0)  //vzE.crossProduct(vy)
		nChange1 = -1;
	
	dp.draw (sArPlateTag[nPlate], _PtG[nPtG + 1], _XW, _YW, nChange1, 0, _kDeviceX); 
		
	dp.draw(pl2);
}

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
M"`'P`>`#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"V74=Z=F2YQ74:91V!I\I#
MJKH(9#V`HY2758TLQ[FG9$.<GU$IDA0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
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
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`'3K0-*^PTNH[U+DD6J<GT&F4=A4^T1:H/JQZMN&:N+NC
M.<>5V%ID!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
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
>1F%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`/_9
`





#End
