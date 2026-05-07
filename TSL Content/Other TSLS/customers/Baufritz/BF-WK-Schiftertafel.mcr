#Version 7
#BeginDescription
Version 1.7   31.07.2006   th@hsbCAD.de
   - bugFix Säge Zone -1
Version 1.6   25.07.2006   th@hsbCAD.de
   - bugFix Ausrichtung Säge Zone -1
Version 1.5   25.07.2006   th@hsbCAD.de
   - bugFixes
Version 1.4   30.05.2006   aj@hsb-cad.com
   - erzeugt einen Sparrenrückschnitt, löscht geneigte Sägelinien und erzeugt um
    das Abstandsmaß verschobene Sägelinien. Streckt untere Platte auf rechteckige Kontur
   - Auswahl: Hauptdachfläche, Dachelement der Nebendachfläche
   - benötigt das TSL 'hsbSägelinie' in der Zeichnung





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
//v: 1.4 relocate the sawline of zone 5   Date: 30/May/2006   Author: Alberto Jena (aj@hsb-cad.com)
//v: 1.3 fix some bugs   Date: 29/May/2006   Author: Alberto Jena (aj@hsb-cad.com)
//v: 1.2 fix some bugs   Date: 17/May/2006   Author: Alberto Jena (aj@hsb-cad.com)
//v: 1.1 fix some bugs   Date: 9/May/2006   Author: Alberto Jena (aj@hsb-cad.com)
//v: 1.0 initial version   Date: 8/May/2006    Author: Alberto Jena (aj@hsb-cad.com)


Unit(1,"mm");

//Prop
PropDouble dOff(0, U(180), T("Offset from Mainroof:"));
PropDouble dOffZone1(1, U(150), T("Offset Zone 1:"));

if (_bOnInsert) {
	
	showDialogOnce();
	ERoofPlane roofplane = getERoofPlane(T("Select Main roof"));
	_Entity.append(roofplane);
	
	_Element.append(getElementRoof(T("Select Child Roofelement")));
	return;
}

//Validate if the Eroof plane exist and if it's valid
if (_Entity.length()==0) return;
ERoofPlane roofpl = (ERoofPlane)_Entity[1];
if (!roofpl.bIsValid()) 
{
	reportMessage("\n"+T("Roof no Valid"));
	return;
}

//Validate if the element roof exist and if it's valid
if (_Element.length()==0) return;
ElementRoof  elRoof = (ElementRoof) _Element[0];
if (elRoof.typeDxfName() != "HSBCADDBELEMENT")
{
	reportMessage("\n"+T("Element no Valid"));
	eraseInstance();
	return;
}

//Main Roof coordinate system
PLine pline = roofpl.plEnvelope();
//pline.vis(1);
CoordSys cs = roofpl.coordSys();

cs.vis(1);


// Child Element Roof Coordinate system
PLine plEl = elRoof.plEnvelope();
Point3d ptTmp[] = plEl.vertexPoints(TRUE);
Point3d ptMid;
ptMid.setToAverage(ptTmp);
CoordSys csEl = elRoof.coordSys();

csEl.vis();
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();
Point3d ptOrg = elRoof.ptOrg();
plEl.vis(2);

//Location of the _Pt0
_Pt0 = csEl.ptOrg();

//Plane of the mair roof
Plane plnRoofpl (cs.ptOrg(), cs.vecZ());

//Plane of the element roof child
Plane plnElRoof (elRoof.ptOrg(), csEl.vecZ());

//Intersection with the pline of child roof and the plane of the main roof
Point3d ptIntersect[] = plEl.intersectPoints(plnRoofpl);
//ptIntersect[0].vis();
//reportNotice(ptIntersect.length());

//check that have at least two pointof intersection
if (ptIntersect.length()<2)
	{
		reportMessage("\n"+T("Roofs don't have a valid intersection"));
		eraseInstance();
		return;
	}

//Vector along the intersection (Y)
Vector3d vecInterY = ptIntersect[0]-(ptIntersect[ptIntersect.length()-1]);
vecInterY.normalize();

//Vector intersection (Z)
Vector3d vecInterZ = csEl.vecZ();
if (_ZW.dotProduct(vecInterZ)<0) vecInterZ=-vecInterZ;

//Vector pointing to the cut (X)
Vector3d vecInterX = vecInterY.crossProduct(vecInterZ);

//visualization of the vector
vecInterX.vis(ptIntersect[0], 1);
vecInterY.vis(ptIntersect[0], 3);
vecInterZ.vis(ptIntersect[0], 150);

//Define the sheets of the diferent zones
Sheet stZone1[]=elRoof.sheet(1);
Sheet stZone5[]=elRoof.sheet(5);
Sheet stZone_1[]=elRoof.sheet(-1);

Beam bmRafters[]=elRoof.beam();



//Define the cutPlane
//BeamCut bmCut (ptIntersect[0], vecInterY, vecInterX, vecInterZ, U(10000), dOff*2, U(500), 0, 0, 0);
BeamCut bmCut (ptIntersect[0], vecInterY, cs.vecZ(), vecInterY.crossProduct(cs.vecZ()), U(10000), dOff*2 + U(1), U(5000), 0, 0, 0);
BeamCut bmCutZone1 (ptIntersect[0], vecInterY, cs.vecZ(), vecInterY.crossProduct(cs.vecZ()), U(10000), dOffZone1*2+ U(1), U(5000), 0, 0, 0);

//Add the cut to the zone 1
for (int i=0; i<stZone1.length(); i++)
	if (stZone1[i].envelopeBody().hasIntersection(bmCut.cuttingBody()))
		stZone1[i].addToolStatic(bmCutZone1);

//Add the cut to the zone 5
for (int i=0; i<stZone5.length(); i++)
	if (stZone5[i].envelopeBody().hasIntersection(bmCut.cuttingBody()))
		stZone5[i].addToolStatic(bmCut);

//Add the cut to the rafters
for (int i=0; i<bmRafters.length(); i++)
	if (bmRafters[i].type() == _kRafter)
			if (bmRafters[i].envelopeBody().hasIntersection(bmCut.cuttingBody()))
				bmRafters[i].addToolStatic(bmCut);

//Array of the zones that need to be deleted the sawlinie
int nZonesToErase[] = {5, -1};

//Array of the zones that need to be created the sawlinie
int nZonesToCreate[] = {1};

//Plane in the location of the cut and the sawline in zone 1
Plane plnCut (ptIntersect[0]+(cs.vecZ()*dOffZone1), cs.vecZ());

//Extreme points in the cut
Point3d ptCutInter[] = plEl.intersectPoints(plnCut);

//check that have at least two points of intersection
if (ptCutInter.length()<2)
	{
		reportMessage("\n"+T("Roofs don't have a valid intersection"));
		eraseInstance();
		return;
	}

//Visualization of the extremepoints in the intersection
ptCutInter[0].vis(0);
ptCutInter[ptCutInter.length()-1].vis(1);

//Prepare to clone the Saw lines TSL	
TslInst tslSaw;
String sScriptName = "hsbSägelinie"; // name of the script for sawLines
Vector3d vecUcsX = _XW;
Vector3d vecUcsY = _YW;
	
Beam lstBeams[0];
Entity lstEnts[1];
lstEnts.setLength(0);
lstEnts.append(elRoof);
Point3d lstPoints[0];
int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];
	
//Parameters for clone tsl		
lstPropString.setLength(0);
lstPropString.append(T("Right"));
lstPropString.append(T("Against course"));
lstPropString.append(T("No"));


// the orientation of the element regarding the valley
int nSideValley =1;
if (vx.dotProduct(ptCutInter[0] - ptMid)< 0)
	nSideValley = -1;

////////////////////////////////////////////////////////////////////////////////////////////////////////
//Erase the sawlines that are in the zone that need to be changed
Group gr = elRoof.elementGroup();
Entity ents[0];
ents = gr.collectEntities(FALSE, ToolEnt(), _kModelSpace);
for (int e = 0; e < ents.length(); e++)
{
	if (ents[e].typeDxfName() == "HSBEELEMENTSAW")
	{
		Point3d ptGrips[]=ents[e].gripPoints();
		if (ptGrips.length() > 0)
		{
			Vector3d vxSaw = ptGrips[0]-ptGrips[1];
			
			// determine zone by location of grips
			double dZoneOffset = vz.dotProduct( ptGrips[0] - ptOrg);
			int nSgn = 1;
			int nMyZn;
			if (dZoneOffset < 0)
				nSgn = -1;
			for (int z = 1; z < 6; z++)
			{
				if (elRoof.zone(nSgn*z).dH()>0)
				{
					double dThisZoneOffset = vz.dotProduct(elRoof.zone(nSgn*z).ptOrg() -ptOrg) + elRoof.zone(nSgn*z).dH()*nSgn;
					if (dZoneOffset >= dThisZoneOffset-U(0.5) && dZoneOffset <= dThisZoneOffset+U(0.5))
						nMyZn = z*nSgn;
				}		
			}
				
			// erase all sawlines in the desired zones
			if (nZonesToErase.find(nMyZn)> -1)
				ents[e].dbErase();
			// erase sloped sawline in zone 1
			if (vecInterY.isParallelTo(vxSaw) && nMyZn == 1)
				ents[e].dbErase();
			// erase sawline in zone 1 at intersection and replace by tsl sawline
			if (abs(vx.dotProduct(ptGrips[0] - ptCutInter[0])) < U(5) && nMyZn == 1)
			{
				Point3d ptValley = ptCutInter[0];
				double dDist2Valley0 = Vector3d(ptGrips[0] - ptValley).length();
				double dDist2Valley1 = Vector3d(ptGrips[1] - ptValley).length();
				
				if (dDist2Valley0 > dDist2Valley1){
					ptGrips.swap(0,1);
					lstPropString[0] = T("Right");
				}
				else
					lstPropString[0] = T("Left");
				
				lstPoints.setLength(0) ;
				lstPoints.append((ptValley-ptGrips[1])/2);
				lstPoints.append(ptValley);
				lstPoints.append(ptGrips[1]);	
				
				lstPropInt.setLength(0);
				lstPropInt.append(nMyZn);
				lstPropInt.append(0);
				lstPropDouble.setLength(0);
				lstPropDouble.append(elRoof.zone(nMyZn).dH() + U(0.5));
				lstPropDouble.append(0);
					
				// create tsl sawline
				tslSaw.dbCreate("hsbSägelinie", vecUcsX,vecUcsY,lstBeams, lstEnts, lstPoints, 
		     			lstPropInt, lstPropDouble, lstPropString ); // create new instance		
					
				// erase source sawline
				ents[e].dbErase();
			}	// endif erase sawline in zone 1 at intersection and replace by tsl sawline
		}// endif ptGrips.length() > 0
	}// endif  "HSBEELEMENTSAW"
}// next e

lstPropString[0] = T("Right");
lstPoints.setLength(0) ;
lstPoints.append (elRoof.ptOrg());
lstPoints.append (ptCutInter[0]);
lstPoints.append (ptCutInter[ptCutInter.length()-1]);

lstPropDouble.setLength(0);
lstPropDouble.append (elRoof.zone(1).dH());//el.zone(3).dH()
lstPropDouble.append (0);
lstPropInt.setLength(0);
lstPropInt.append (1);//Zone for cloned tsl
lstPropInt.append (1);//Tooling index for cloned tsl
tslSaw.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,lstPropInt, lstPropDouble,lstPropString ); 

lstPoints.setLength(0);

//Plane in the location of the sawline in zone 5
Plane plnCutZone5 (ptIntersect[0]+(cs.vecZ()*dOff), cs.vecZ());

//Extreme points in the sawline for zone 5
ptCutInter.setLength(0);
ptCutInter = plEl.intersectPoints(plnCutZone5);

//
ptCutInter[0].vis(2);
ptCutInter[ptCutInter.length()-1].vis(2);

lstPoints.append (elRoof.ptOrg());
lstPoints.append (ptCutInter[0]);
lstPoints.append (ptCutInter[ptCutInter.length()-1]);

lstPropDouble.setLength(0);
lstPropDouble.append (elRoof.zone(5).dH());//el.zone(3).dH()
lstPropDouble.append (0);
lstPropInt.setLength(0);
lstPropInt.append (5);//Zone for cloned tsl
lstPropInt.append (1);//Tooling index for cloned tsl
tslSaw.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,lstPropInt, lstPropDouble,lstPropString ); 


//Point to validate the lowest sheet
Point3d ptMin=elRoof.ptOrg()+elRoof.vecY()*U(500);

//Lowest sheet
Sheet shLow;

//Look all the sheets of the zone -1 to fine the lowest sheet
for (int i=0; i<stZone_1.length(); i++)
{
	Point3d ptExtreme[] = stZone_1[i].envelopeBody().extremeVertices(elRoof.vecY());
	if (elRoof.vecY().dotProduct(elRoof.ptOrg()-ptExtreme[0])<elRoof.vecY().dotProduct(elRoof.ptOrg()-ptMin))
	{
		ptMin=ptExtreme[0];
		shLow=stZone_1[i];
	}
}

//////Made the Lowest Sheet square

//Coordinate system of the sheet
CoordSys csSh = shLow.coordSys();
csSh.vis();

//Extreme pointof the lower sheet
Point3d ptShLow[]=shLow.plEnvelope().vertexPoints(TRUE);
Point3d ptUp;
Point3d ptDown;

//lenght of the diagonal
double dDiag=0;

//Find the two point that determine the diagonal
for (int i=0; i<ptShLow.length()-1; i++)
{
	for (int j=1; j<ptShLow.length();j++)
	{
		if(dDiag<(ptShLow[i]-ptShLow[j]).length())
		{
			ptUp=ptShLow[i];
			ptDown=ptShLow[j];
			dDiag=(ptShLow[i]-ptShLow[j]).length();
		}
	}
}

ptUp.vis(1);
ptDown.vis(1);

//Diagonal Line of the sheet
LineSeg ls (ptUp, ptDown);

//Sizes of the sheet
double dshL = csSh.vecX().dotProduct(ptUp-ptDown);
double dshW = csSh.vecZ().dotProduct(ptUp-ptDown);

//Polyline for the new sheet
PLine plShSquare (csEl.vecZ());
plShSquare.addVertex(ls.ptMid()-csSh.vecX()*(dshL*0.5)+csSh.vecZ()*(dshW*0.5));
plShSquare.addVertex(ls.ptMid()+csSh.vecX()*(dshL*0.5)+csSh.vecZ()*(dshW*0.5));
plShSquare.addVertex(ls.ptMid()+csSh.vecX()*(dshL*0.5)-csSh.vecZ()*(dshW*0.5));
plShSquare.addVertex(ls.ptMid()-csSh.vecX()*(dshL*0.5)-csSh.vecZ()*(dshW*0.5));

plShSquare.close();

plShSquare.vis(1);

//Change the shape of the sheet
Sheet shSquare [0];
shSquare=shLow.joinRing(plShSquare, FALSE);

//If we have a ring so we need to join that with the original sheet
if (shSquare.length()>1)
	shSquare[0].dbJoin(shLow);
	
//Made the saw lines in the zone -1
//Plines points for sawline
lstPropDouble.setLength(0);
lstPropDouble.append (elRoof.zone(-1).dH());
lstPropDouble.append (0);
lstPropInt.setLength(0);
lstPropInt.append (-1);//Zone for cloned tsl
lstPropInt.append (1);//Tooling index for cloned tsl

lstPoints.setLength(0) ;
lstPoints.append (elRoof.ptOrg());

lstPropString[0] = T("Right");
lstPoints.append (ls.ptMid() + vy *(abs(dshL)*0.5)- vx *(abs(dshW)*0.5));	
lstPoints.append (ls.ptMid() - vy *(abs(dshL)*0.5)- vx *(abs(dshW)*0.5));
lstPoints.append (ls.ptMid() - vy *(abs(dshL)*0.5)+ vx *(abs(dshW)*0.5));
lstPoints.append (ls.ptMid() + vy *(abs(dshL)*0.5)+ vx *(abs(dshW)*0.5));	

tslSaw.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts, lstPoints,lstPropInt, lstPropDouble,lstPropString ); 


//Erase the main TSL
eraseInstance();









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
M"`%V`9`#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P":LF"84AA0`$9%`"*>H/44
MP`?*<=CTH`4C(I`0NISG`_\`KUK"70I,B#E3B/D]O\^U4TF)D@3<=[G<?TK/
MT,FQ=Q;B,9([]A1;N"5P"YY^^X[G[H_S_G%%RTK#]OS*6.34W&"?ZV3ZC^54
MMA#T^XOTJP%H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`(WF5<CDD?SH`C12QR
MQR3R3Z^PI2=E8IZ:?>2*.^!QZ<!CZ#V'_P!>L6(>.2.<GKG^9_PHV_K^OF`\
M#`P*7F)]A/O-[#]3_P#6_P`]*6PQ2<G:/QH`6D,*`"@!&4,,,,BFG81#*#&/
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
/UJ!-7$C<2)N`Q00U8/_9
`





#End
