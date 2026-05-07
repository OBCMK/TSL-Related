#Version 8
#BeginDescription
Creates left and right beams and a NO STUD location between these new beams


2.6 10-1-2022 Fix determination of the midpoint of the element, to find al interfering studs.
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 2
#MinorVersion 6
#KeyWords 
#BeginContents
/*
#Versions
//2.6 10-1-2022 Fix determination of the midpoint of the element, to find al interfering studs.
//2.5 06/09/2021 Project Pt0 to the bottom of the wall Author: Robert Pol
* REVISION HISTORY
* -------------------------
*date: 22.10.2018 - Mick Kelly (mick.kelly@entekra.com)
*version 1.0: Edge studs will now be assigned as critical studs || blocking wxh is now defaulted to 0 || hatch style is now defined as ANSI31 with scale set to 3" || Material is now defaulted to DF No.2
*
*date: 15.11.2018 - Mick Kelly (mick.kelly@entekra.com)
*version 1.1: SetSequenceNumber has been updated to 150 so this TSL will run after the automatic hsb_checkModularStuds
*
*date: 30.05.2019 - Mick Kelly (mick.kelly@entekra.com)
*version 1.2: Set Default Material to DF No. 2
*
*date: 05.08.2020 - Mick Kelly (mick.kelly@entekra.com)
*version 1.3: Show Hatch on plan view
*
*date: 06.08.2020 - Mick Kelly (mick.kelly@entekra.com)
*version 1.4: Addition of new DisplayRep into TSL
*
*date: 10.12.2020 - Ronald van Wijngaarden (support.nl@hsbcad.com)
*version 1.5: Enhance tls, and add options for left/ right stud independent, add option on insert to pick point between 2 studs or pick point and give in no stud zone width.
*
*date: 21.01.2021 - Ronald van Wijngaarden (support.nl@hsbcad.com)
*version 1.6: Add recaltrigger, change the studsizes (only let the stud with be set), and add option to choose wheter to use the generated stud spacing or not (when picking a custom center point)
*
*date: 27.01.2021 - Ronald van Wijngaarden (support.nl@hsbcad.com)
*version 1.7: Remove tolerance at setting the NoStudWidth.
*
*date: 28.01.2021 - Ronald van Wijngaarden (support.nl@hsbcad.com)
*version 2.0: Changed approach. Clean up code. Set distribution width from centerpoint left beam, to centerpoint right beam.
*
*date: 08.02.2021 - Ronald van Wijngaarden (support.nl@hsbcad.com)
*version 2.1: Add possibility to place tsl when element is not generated yet. 
*
*date: 08.02.2021 - Ronald van Wijngaarden (support.nl@hsbcad.com)
*version 2.2: Fix issue with default width of "Stud Size"
*
*date: 20.06.2021 - Mick Kelly
*version 2.3: Addition of Export to DXA and addition of text for Controller Screen. 

2.5 06/09/2021 Project Pt0 to the bottom of the wall Author: Robert Pol
*/

_ThisInst.setSequenceNumber(130);

Unit(1,"inch");

double dIconSize=U(.75);
double dBaseLnOff=0.25*dIconSize;
double dWallOffset=U(4);

////////////////////////////////////////////////////
//Blocking choice list
String arName[0];
String arMat[0];
double arDy[0];
double arDz[0];

arName.append("Stud Size");arMat.append("DF No. 2");arDy.append(U(1.5));arDz.append(U(1.5));
arName.append("2x");arMat.append("DF No. 2");arDy.append(U(1.5));arDz.append(U(1.5));
arName.append("3x");arMat.append("DF No. 2");arDy.append(U(2.5));arDz.append(U(1.5));
arName.append("4x");arMat.append("DF No. 2");arDy.append(U(3.5));arDz.append(U(1.5));
arName.append("6x");arMat.append("DF No. 2");arDy.append(U(5.5));arDz.append(U(1.5));
arName.append("8x");arMat.append("DF No. 2");arDy.append(U(7.5));arDz.append(U(1.5));

///////////////////////////////////////////////////////////////////////////////////
//Set some Properties
int strProp=0,nProp=0,dProp=0;
String arNY[]={"No","Yes"};
String category;

//Left Stud
PropString sCreateLeftStud (strProp++, arNY, "Create left stud", 1);
sCreateLeftStud.setDescription(T("|Choose wheter to create a new left stud. Only possible when using option 2 in the insert, choosing a custom midpoint for the area.|"));
sCreateLeftStud.setCategory(category);

PropString sStudsizeLeft (strProp++, arName, "Left stud size", 0);
sStudsizeLeft.setDescription(T("|Choose left stud size|"));
sStudsizeLeft.setCategory(category);

//Right Stud
PropString sCreateRightStud (strProp++, arNY, "Create right stud", 1);
sCreateRightStud.setDescription(T("|Choose wheter to create a new right stud. Only possible when using option 2 in the insert, choosing a custom midpoint for the area.|"));
sCreateRightStud.setCategory(category);

PropString sStudsizeRight (strProp++, arName, "Right stud size", 0);
sStudsizeRight.setDescription(T("|Choose right stud size|"));
sStudsizeRight.setCategory(category);

//No stud zone properties
category = T("|No stud zone properties|");
PropString sUseWallStudSpacing (strProp++, arNY, "Use the wall stud spacing", 1);
sUseWallStudSpacing.setDescription(T("|Choose wheter you want to use the stud spacing as used in the wall|"));
sUseWallStudSpacing.setCategory(category);

PropDouble dNoStudWidth(dProp,U(14.5), T("No Stud Zone Width"));dProp++;
dNoStudWidth.setCategory(category);

category = T("|Display|");
PropString strHatch(strProp,_HatchPatterns,T("Hatch pattern"),_HatchPatterns.find("ANSI31"));strProp++;
strHatch.setCategory(category);

PropDouble dHScale(dProp,U(3),T("Hatch Scale"));dProp++;
dHScale.setCategory(category);

PropInt dHAngle(nProp,U(0),T("Hatch Angle"));nProp++;
dHAngle.setCategory(category);




if(_bOnInsert){
	if (insertCycleCount()>1) { eraseInstance(); return; }
	//Select an element
	_Entity.append(getElement(T("\nSelect a wall to place no framing area")));
	
	String stInsertChoice = getString( T("|Insert option| => " + " [" + T("|Autofill area: Select a point between two studs|") + "/" + T("|Custom width: Select a point and define a custom width|") + "] "));
		
	if (stInsertChoice == "A")
	{
		_Pt0 = getPoint(T("\nSelect a point between 2 studs"));
		_Map.setInt("insert", 0);		
	}
	if (stInsertChoice == "C")
	{
		_Pt0 = getPoint(T("\nSelect the center point and define the area width in the properties"));
		_Map.setInt("insert", 1);
	}
	
	if(stInsertChoice == "A")
	{
		sCreateLeftStud.setReadOnly(1);
		sCreateLeftStud.setDescription(T("|Property not available Autofill active|"));
		
		sStudsizeLeft.setReadOnly(1);
		sStudsizeLeft.setDescription(T("|Property not available Autofill active|"));
		
		sCreateRightStud.setReadOnly(1);
		sCreateRightStud.setDescription(T("|Property not available Autofill active|"));
		
		sStudsizeRight.setReadOnly(1);
		sStudsizeRight.setDescription(T("|Property not available Autofill active|"));
		
		dNoStudWidth.setReadOnly(1);	
		dNoStudWidth.setDescription(T("|Property not available Autofill active|"));
		
		sUseWallStudSpacing.setReadOnly(1);
		sUseWallStudSpacing.setDescription(T("|Property not available Autofill active|"));
	}

	showDialog();
}

//Recalctrigger
String strRecalcTsl = T("|Recalc properties|");
addRecalcTrigger (_kContext, strRecalcTsl);

int insertChoice = _Map.getInt("insert");
int createLeftStud = arNY.find(sCreateLeftStud, 1);
int createRightStud = arNY.find(sCreateRightStud, 1);
int leftStudSize = arName.find(sStudsizeLeft, 0);
int rightStudSize = arName.find(sStudsizeRight, 0);
int useGeneratedStudSpacing = arNY.find(sUseWallStudSpacing, 1);

//Check if there are elements selected. If not erase instance and return to drawing.
if(_Entity.length()==0){eraseInstance(); return;}
Entity entWall=_Entity[0];
ElementWall el=(ElementWall)entWall;
Wall w=(Wall)entWall;
if( !w.bIsValid() ){eraseInstance(); return;}

//autoprops
Map mpAutoProps=entWall.getAutoPropertyMap();

CoordSys csEl = w.coordSys();
double dElW=w.instanceWidth();
double dElH=w.baseHeight();

if(el.bIsValid()){
	csEl=el.coordSys();
	dElW=el.dBeamWidth();
}
else if(mpAutoProps.hasDouble("Width"))dElW=mpAutoProps.getDouble("Width");

Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();

_Pt0 = _Pt0.projectPoint(Plane(csEl.ptOrg(), vy), U(0));

//Create projection planes
Point3d ptBack(el.zone(-1).coordSys().ptOrg());
//ptBack.vis();
Point3d ptFront(el.zone(1).coordSys().ptOrg());
//ptFront.vis();

Plane pnBack(ptBack, -csEl.vecZ());
Plane pnFront(ptFront, -csEl.vecZ());
Point3d pt0Back = _Pt0.projectPoint(pnBack, U(0));

//set _Pt0 to centerpoint of zone 0
double zone0Thickness = abs(vz.dotProduct(ptFront - ptBack));
Point3d centerPoint = pt0Back;
centerPoint += vz * (zone0Thickness * 0.5);
_Pt0 = centerPoint;

Point3d zoneStartPointFront;
Point3d zoneEndPointBack;

Point3d distributionPointLeft;
Point3d distributionPointRight;
Point3d noStudZonePtLeft;
Point3d noStudZonePtRight;

Beam bmLeft;
Beam bmRight;

double elementHeightTotal = abs(vy.dotProduct(el.segmentMinMax().ptStart() - el.segmentMinMax().ptEnd()));

Point3d newPt0 = _Pt0;
Point3d centerPointNew;
LineSeg lineDistance;
double areaWidth;

//Get left and right beam
Beam elBeams[]=el.beam();
Beam arBmsV[]=el.vecY().filterBeamsParallel(elBeams);
//if(elBeams.length()==0)return;

double halfElementHeight = abs(vy.dotProduct((el.segmentMinMax().ptStart() - el.segmentMinMax().ptEnd()) / 2));
Point3d linePoint = _Pt0 + (vy * halfElementHeight);
linePoint.vis();
Beam beamsLeft[] = Beam().filterBeamsHalfLineIntersectSort(arBmsV, linePoint, -vx);
Beam beamsRight[] = Beam().filterBeamsHalfLineIntersectSort(arBmsV, linePoint, vx);

if(beamsLeft.length() > 0)
{	
	bmLeft = beamsLeft[0];
}
if(beamsRight.length() > 0)
{
	bmRight = beamsRight[0];
}

//Define width of no stud area
if(insertChoice == 0) // autofill area between 2 studs
{
	noStudZonePtLeft = bmLeft.ptCen() + vx * (beamsLeft[0].dD(vx) / 2);
	noStudZonePtRight = bmRight.ptCen() - vx * (beamsRight[0].dD(vx) / 2);
	lineDistance = LineSeg (noStudZonePtLeft, noStudZonePtRight);
	areaWidth = lineDistance.length();
	centerPointNew = lineDistance.ptMid();
}

if(insertChoice == 1 && useGeneratedStudSpacing == 0) //Custom width defined by user
{
	centerPointNew = linePoint;
	distributionPointLeft = centerPointNew - vx * (dNoStudWidth / 2);
	noStudZonePtLeft = distributionPointLeft + vx * (arDy[leftStudSize] / 2);
	
	distributionPointRight = centerPointNew + vx * (dNoStudWidth / 2);
	noStudZonePtRight = distributionPointRight - vx * (arDy[rightStudSize] / 2);
}

if(insertChoice == 1 && useGeneratedStudSpacing == 1) //Use stud spacing and have ability to change studs
{
	distributionPointLeft = bmLeft.ptCen();
	noStudZonePtLeft = bmLeft.ptCen() + vx * (bmLeft.dD(vx) / 2);
	
	distributionPointRight = bmRight.ptCen();
	noStudZonePtRight = bmRight.ptCen() - vx * (bmRight.dD(vx) / 2);
	
	lineDistance = LineSeg (noStudZonePtLeft, noStudZonePtRight);
	areaWidth = lineDistance.length();
	centerPointNew = lineDistance.ptMid();
}

//Project point left to front, and point right to back plane
Point3d ptFrontPlaneLeft = noStudZonePtLeft.projectPoint(pnFront, U(0));
Point3d ptBackPlaneRight = noStudZonePtRight.projectPoint(pnBack, U(0));


if(_bOnInsert || _kExecuteKey==strRecalcTsl || _bOnElementConstructed){

	Beam arBm[] = el.beam();
	Beam arBmV[] = el.vecY().filterBeamsParallel(arBm);
	if (arBm.length() == 0)return;
	
	Body bdToCheck;
	
	if (insertChoice == 1)
	{	
		Body bdCen(newPt0, vx, vy, vz, dNoStudWidth, U(50), dElW, 0, 0, 0);
		bdToCheck = bdCen;
		
		//Count the amount of panhands
		int nPanHandCount = 0;
		for (int i = 0; i < arBm.length(); i++) {
			Entity ent = arBm[i].panhand();
			if (ent.bIsValid())nPanHandCount++;
		}
		if (arBm.length() - nPanHandCount < 1) return;
		
		//Start stud cleanup
		for (int i = 0; i < arBmV.length(); i++) 
		{
			Body bdStud = arBmV[i].envelopeBody();
			Point3d arPtLR[] = bdStud.extremeVertices(el.vecX());
			
			if (bdStud.hasIntersection(bdCen))
			{
				reportMessage("beamcode = " + arBmV[i].beamCode());
				arBmV[i].dbErase();
				reportMessage("\n" + scriptName() + " deleted a stud on wall " + el.number() );
				continue;
			}
		}		
	}
	
	//Create new beams
	if(insertChoice == 1)
	{
		Beam arBmNew[0];
		if (createLeftStud)
		{
			Beam bmNew0;
			Point3d newPointLeft;
			
			if (leftStudSize != 0)
			{	
				bmNew0.dbCreate(distributionPointLeft, el.vecY(), -el.vecX(), el.vecZ(), U(20), arDy[leftStudSize], dElW, 1, 0, 0);
				bmNew0.setHsbId("114");
				bmNew0.setName(arName[leftStudSize]);
				bmNew0.setBeamCode("Critical");
				bmNew0.setType(_kPost);
				bmNew0.setMaterial(arMat[leftStudSize]);
				bmNew0.setColor(6);
				bmNew0.assignToElementGroup(el, TRUE, 0, 'Z');
				arBmNew.append(bmNew0);
				
				newPointLeft = distributionPointLeft + vx * (arDy[leftStudSize] / 2);
				ptFrontPlaneLeft = newPointLeft.projectPoint(pnFront, U(0));
			}
			else
			{
				bmNew0.dbCreate(distributionPointLeft, el.vecY(), -el.vecX(), el.vecZ(), U(20), U(1.5), dElW, 1, 0, 0);
				bmNew0.setHsbId("114");
				bmNew0.setName("Critical Stud");
				bmNew0.setBeamCode("Critical");
				bmNew0.setType(_kPost);
				bmNew0.setMaterial("DF No. 2");
				bmNew0.setColor(6);
				bmNew0.assignToElementGroup(el, TRUE, 0, 'Z');
				arBmNew.append(bmNew0);
				
				newPointLeft = distributionPointLeft + vx * (U(1.5) / 2);
				ptFrontPlaneLeft = newPointLeft.projectPoint(pnFront, U(0));
			}
			for (int b = 0; b < arBmV.length(); b++) {
				Body bdyStud = arBmV[b].envelopeBody();
				Body bdNewStud = bmNew0.envelopeBody();
				if (bdNewStud.hasIntersection(bdyStud))
				{
					arBmV[b].dbErase();
				}
			}
		}
		
		if (createRightStud)
		{
			Beam bmNew1;
			Point3d newPointRight;
			
			if (rightStudSize != 0)
			{
				bmNew1.dbCreate(distributionPointRight, el.vecY(), el.vecX(), el.vecZ(), U(20), arDy[rightStudSize], dElW, 1, 0, 0);
				bmNew1.setHsbId("114");
				bmNew1.setName(arName[rightStudSize]);
				bmNew1.setBeamCode("Critical");
				bmNew1.setMaterial(arMat[rightStudSize]);
				bmNew1.setType(_kPost);
				bmNew1.setColor(6);
				bmNew1.assignToElementGroup(el, TRUE, 0, 'Z');
				arBmNew.append(bmNew1);
				
				newPointRight = distributionPointRight - vx * (arDy[rightStudSize] / 2);
				ptBackPlaneRight = newPointRight.projectPoint(pnBack, U(0));
			}
			else
			{
				bmNew1.dbCreate(distributionPointRight, el.vecY(), el.vecX(), el.vecZ(), U(20), U(1.5), dElW, 1, 0, 0);
				bmNew1.setHsbId("114");
				bmNew1.setName("Critical Stud");
				bmNew1.setBeamCode("Critical");
				bmNew1.setMaterial("DF No. 2");
				bmNew1.setType(_kPost);
				bmNew1.setColor(6);
				bmNew1.assignToElementGroup(el, TRUE, 0, 'Z');
				arBmNew.append(bmNew1);
				
				newPointRight = distributionPointRight - vx * (U(1.5) / 2);
				ptBackPlaneRight = newPointRight.projectPoint(pnBack, U(0));
			}	
				for (int c = 0; c < arBmV.length(); c++) {
				Body bdyStud = arBmV[c].envelopeBody();
//				bdyStud.vis();
				Body bdNewStud = bmNew1.envelopeBody();
//				bdNewStud.vis();
				if (bdNewStud.hasIntersection(bdyStud))
				{
					arBmV[c].dbErase();
				}
			}
		}
		
		//remove None vertical beams
		for(int r=arBm.length()-1;r>-1;r--)	if(arBm[r].vecX().isParallelTo(el.vecY()))arBm.removeAt(r);
	
		for (int b=0; b<arBmNew.length(); b++) {
			for (int nSide=0; nSide<2; nSide++) { // loop for positive and negative side
				
				Beam bm = arBmNew[b];
				Point3d ptBm = bm.ptCen();
				Vector3d vecBm = bm.vecX();
				if (nSide==1) vecBm = -vecBm;
				Beam arBeamHit[] = bm.filterBeamsHalfLineIntersectSort(arBm, ptBm ,vecBm );
				// loop over the hit beams, and find the first top or bottom plate
				for (int h = 0; h < arBeamHit.length(); h++)
				{
					Beam bmHit = arBeamHit[h];
					int nBeamType = arBeamHit[h].type();
					if (nBeamType == _kSFTopPlate || nBeamType == _kSFBottomPlate || nBeamType == _kSFAngledTPLeft || nBeamType == _kSFAngledTPRight) {
						bm.stretchDynamicTo(bmHit);
						break; //out of inner for loop, only stretch to one
					}
				}
			}
		}
	}			
	
}

zoneStartPointFront = ptFrontPlaneLeft;
zoneEndPointBack = ptBackPlaneRight;

PLine rect(csEl.vecZ());
rect.createRectangle(LineSeg(zoneStartPointFront, zoneEndPointBack), csEl.vecX(), - csEl.vecY());

PLine rect2(csEl.vecZ());
rect2.createRectangle(LineSeg(zoneStartPointFront, zoneEndPointBack + vy * elementHeightTotal), csEl.vecX(), - csEl.vecZ());

//Display
Display dp(1);
dp.showInDxa(true);
dp.draw(rect);
dp.draw(rect2);
PlaneProfile ppH(rect);
PlaneProfile ppH2(rect2);

Hatch h(strHatch,dHScale);
h.setAngle(dHAngle);
dp.showInDxa(true);
dp.draw(ppH,h);
dp.draw(ppH2, h);
dp.textHeight(2.5);
dp.draw("No Stud Zone", _Pt0, csEl.vecY() ,csEl.vecX(), 1, 3);
dp.showInDispRep("No Stud Zone");
exportToDxi(true);

assignToLayer(w.layerName());
assignToElementGroup(el,TRUE,0,'E');

//No stud range
double noStudOffset = 0;
el.setRangeNoDistributionStud(zoneStartPointFront + vx * noStudOffset,zoneEndPointBack - vx * noStudOffset);
//set Proper stud width
arDy[0]=el.dBeamWidth();

return;
#End
#BeginThumbnail













#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HOSTSETTINGS">
      <dbl nm="PREVIEWTEXTHEIGHT" ut="L" vl="0.03937008" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BREAKPOINTS" />
    </lst>
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Fix determination of the midpoint of the element, to find al interfering studs." />
      <int nm="MAJORVERSION" vl="2" />
      <int nm="MINORVERSION" vl="6" />
      <str nm="DATE" vl="1/10/2022 11:42:49 AM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Project Pt0 to the bottom of the wall" />
      <int nm="MAJORVERSION" vl="2" />
      <int nm="MINORVERSION" vl="5" />
      <str nm="DATE" vl="9/6/2021 11:52:41 AM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Fix issue with default width of &quot;Stud Size&quot;" />
      <int nm="MAJORVERSION" vl="2" />
      <int nm="MINORVERSION" vl="2" />
      <str nm="DATE" vl="2/8/2021 3:23:21 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl=" Add possibility to place tsl when element is not generated yet. " />
      <int nm="MAJORVERSION" vl="2" />
      <int nm="MINORVERSION" vl="1" />
      <str nm="DATE" vl="2/8/2021 10:56:43 AM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Changed approach. Clean up code. Set distribution width from centerpoint left beam, to centerpoint right beam." />
      <int nm="MAJORVERSION" vl="2" />
      <int nm="MINORVERSION" vl="0" />
      <str nm="DATE" vl="1/28/2021 8:40:00 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Remove tolerance at setting the NoStudWith" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="7" />
      <str nm="DATE" vl="1/27/2021 10:11:57 PM" />
    </lst>
  </lst>
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End