#Version 7
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
26.09.2008  -  version 0.21










#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 21
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2008 by
*  hsbSOFT N.V.
*  THE NETHERLANDS
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT N.V., or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
* REVISION HISTORY
* -------------------------
*
* Created by: Anno Sportel (as@hsb-cad.com)
* date: 20.05.2008
* version 0.1:	Pilot version
* date: 21.05.2008
* version 0.2:	Draw the electrical boxes
* version 0.3:	Implemented visualization and drills in the sheeting
* date: 22.05.2008
* version 0.4:	Draw the realbody of the electrical boxes
* version 0.5: 	"Plastslang Boj" always has a bending radius of 8 * dDiameter
*				Correct rotation direction
* version 0.6: 	Use ptMid of el.segmentMinMax instead of centroid point of body calculated with zone.dH() (== 0 during dwg open)
* date: 10.06.2008
* version 0.7:	Make this one a master-slave, find intersection automatically
* date: 16.06.2008
* version 0.8:	Use zone.dH() to calculate element thickness
*				Reposition body of element
* date: 19.06.2008
* version 0.9:	Solve bug on representation for front and back (hatching)
*				Drill beams too, if conduit goes through
* date: 20.06.2008
* version 0.10:Add text to conduits over Ø 20 mm
* date: 23.06.2008
* version 0.11:Correct position check on Boxes
* version 0.12:Make label on conduits readable from both sides
* date: 24.06.2008
* version 0.13:Always drill full length of conduit.
* date: 02.07.2008
* version 0.14:Filter on beamcode, label, material and hsbId added
*				Add a solidsubtract for the fittings
* date: 30.07.2008
* version 0.15:Erase tsl if element is not valid
* date: 15.08.2008
* version 0.16:Add filter for horizontal beams
*				Add option to turn solidsubtract for fittings on and off
* date: 21.08.2008
* version 0.17:Add filter for horizontal sheets
*				Rename property for solidsubtract for fittings
*				Add option to extend vertical conduit
* date: 26.08.2008
* version 0.18:Extend conduits on start and end
*				JunctionBoxes are always drilled
* date: 27.08.2008
* version 0.19:Split color of conduit and text next to conduit
* date: 28.08.2008
* version 0.20:Add text height to text next to conduits
* date: 26.09.2008
* version 0.21:Add text as a single tsl.
*
*/

//Used to round numbers
double dEps(U(.1,"mm"));

// filter beams with beamcode
PropString sFilterBC(0,"",T("Filter beams with beamcode"));
String sFBC = sFilterBC + ";";
String arSFBC[0];
int nIndexBC = 0; 
int sIndexBC = 0;
while(sIndexBC < sFBC.length()-1){
  String sTokenBC = sFBC.token(nIndexBC);
  nIndexBC++;
  if(sTokenBC.length()==0){
    sIndexBC++;
    continue;
  }
  sIndexBC = sFBC.find(sTokenBC,0);
  sTokenBC.trimLeft();
  sTokenBC.trimRight();
  arSFBC.append(sTokenBC);
}



// filter GenBeams with label
PropString sFilterLabel(1,"",T("Filter beams/sheets with label/material"));
String sFLabel = sFilterLabel + ";";
String arSFLabel[0];
int nIndexLabel = 0; 
int sIndexLabel = 0;
while(sIndexLabel < sFLabel.length()-1){
  String sTokenLabel = sFLabel.token(nIndexLabel);
  nIndexLabel++;
  if(sTokenLabel.length()==0){
    sIndexLabel++;
    continue;
  }
  sIndexLabel = sFilterLabel.find(sTokenLabel,0);

  arSFLabel.append(sTokenLabel);
}

String arSFilterDirection[] = {T("None"), T("Horizontal"), T("Vertical")};
PropString sFilterBeamDirection(2, arSFilterDirection, T("Filter beam direction"));
PropString sFilterSheetDirection(3, arSFilterDirection, T("Filter sheet direction"));

String arSYesNo[] = {T("Yes"), T("No")};
int arNYesNo[] = {_kYes, _kNo};
PropString sSubtractFittings(4, arSYesNo ,T("Drill fittings (bended MEP objects)"),1);

PropDouble dExtendVerticalConduits(0, U(50), T("Extend vertical conduits [mm]"));

PropString sResetText(5, arSYesNo, T("|Reset the text|"));
int nResetText = arNYesNo[arSYesNo.find(sResetText,1)];

PropString sDimStyle(6, _DimStyles, T("|Dimension style|"));

//Used diameters					for these part types
double arDDiameter[0];			String arSPartName[0];
arDDiameter.append(U(70));		arSPartName.append("BP202");
arDDiameter.append(U(80));		arSPartName.append("BP201");
arDDiameter.append(U(80));		arSPartName.append("YP-DT13");

//Valid MEP objects
String arSValidObjectTypes[] = {
	"AecbDbConduit",
	"AecbDbConduitFitting",
	"AecbDbMvPart"
};

//Valid connection domain
String arSValidConnectionDomains[] = {
	"Conduit_Component"
};

//Key to get connection domain out of auto property map
String arSKeys[] = {
	"Connection Domain"
};

//Display settings
//Connection box
int nColorConnectionBox = 91;
//Conduit
double arDDiameterConduit[0];			int arNColorConduit[0];			int arNColorTextConduit[0];			String	arSTextConduit[0];		double arDDiameterDrill[0];
arDDiameterConduit.append(U(16));		arNColorConduit.append(130);	arNColorTextConduit.append(7);		arSTextConduit.append("");		arDDiameterDrill.append(U(20));
arDDiameterConduit.append(U(20));		arNColorConduit.append(130);	arNColorTextConduit.append(7);		arSTextConduit.append("Ø20");	arDDiameterDrill.append(U(25));
arDDiameterConduit.append(U(32));		arNColorConduit.append(111);	arNColorTextConduit.append(7);		arSTextConduit.append("Ø32");	arDDiameterDrill.append(U(37));
//Fitting
int nColorFitting = 91;

//Insert
if(_bOnInsert){
	//Only one execution loop
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	showDialog();
	
	//Select the elements
	PrEntity ssElements(T("Select the elements"), Element());
	Element arEl[0];
	if( ssElements.go() ){
		arEl.append(ssElements.elementSet());
	}
	
	//Select the MEP objects
	PrEntity ssMEP(T("Select the electrical MEP objects"), Entity());
	Entity arMEP[0];
	if( ssMEP.go() ){
		Entity arEnt[] = ssMEP.set();
		for( int e=0;e<arEnt.length();e++ ){
			Entity ent = arEnt[e];
			
			//Get the object type
			String sObjectType = ent.typeName();
			
			//Check the type. Must be one of the valid object types (see list at top of tsl)
			if( arSValidObjectTypes.find(sObjectType) != -1 ) {
				//Multi view Part must have a valid domain
				if( sObjectType == "AecbDbMvPart" ){
					Map mapEnt = ent.getAutoPropertyMap(arSKeys);
					if( arSValidConnectionDomains.find(mapEnt.getString("Connection Domain")) == -1 )continue;
				}
				//Valid one.. add it!
				arMEP.append(ent);
			}
		}
	}
	
	String sScriptName = scriptName();
	Vector3d vUcsX = _XU;
	Vector3d vUcsY = _YU;
	
	int arNPropInt[0];
	double arDPropDouble[0];
	String arSPropString[0];
	arSPropString.append(sFilterBC);
	arSPropString.append(sFilterLabel);
	arSPropString.append(sFilterBeamDirection);
	arSPropString.append(sSubtractFittings);
	
	Point3d arPt[0];
	GenBeam arGBm[0];
	Entity arEnt[0];
	
	for( int i=0;i<arEl.length();i++ ){
		Element el = arEl[i];
		double dElH;
		for(int i=-5;i<6;i++ ){
			dElH += el.zone(i).dH();
		}
//		double dElH = el.dPosZOutlineFront() - el.dPosZOutlineBack();
		
		Body bdEl(el.plEnvelope(el.ptOrg() + el.vecZ() * el.dPosZOutlineFront()), el.vecZ() * dElH, -1);
		
		Entity arIntersectingMEP[0];
		for( int j=0;j<arMEP.length();j++ ){
			Entity entMEP = arMEP[j];
			
			Body bdEntMEP = entMEP.realBody();
			if( bdEl.hasIntersection(bdEntMEP) ){
				arIntersectingMEP.append(entMEP);
			}
		}
		
		arEnt.setLength(0);
		arEnt.append(el);
		arEnt.append(arIntersectingMEP);
		if( arEnt.length() > 1 ){//At least an element and a MEP object needed		
			Map mapTsl;
			mapTsl.setInt("TextTslsPlaced", FALSE);
			TslInst thisTsl;
			thisTsl.dbCreate(sScriptName, vUcsX, vUcsY, arGBm, arEnt, arPt, arNPropInt, arDPropDouble, arSPropString, _kModelSpace, mapTsl);
		}
	}
		
	//Delete this one
	eraseInstance();
	return;
}

int bSubtractFittings = arNYesNo[arSYesNo.find(sSubtractFittings,1)];

//Check the number of selected entities. Non of the arrays can be empty
if( _Entity.length() == 0 ){
	eraseInstance();
	return;
}

//Check if text is placed
//int bTextTslsPlaced = FALSE;
int bTextTslsPlaced = _Map.getInt("TextTslsPlaced");
_Map.setInt("TextTslsPlaced", TRUE);

//Reset text?
if( nResetText ){
	bTextTslsPlaced = FALSE;
}

//Add recal triggers to the context menu
String sAddMEPObjects = T("Add MEP objects");  	
//addRecalcTrigger(_kContext, sAddMEPObjects );  	
if( _kExecuteKey==sAddMEPObjects ){  	
	//Select the MEP objects
	PrEntity ssE(T("Select the electrical MEP objects"), Entity());
	if( ssE.go() ){
		Entity arEnt[] = ssE.set();
		for( int e=0;e<arEnt.length();e++ ){
			Entity ent = arEnt[e];
			
			//Get the object type
			String sObjectType = ent.typeName();
			
			//Check the type. Must be one of the valid object types (see list at top of tsl)
			if( arSValidObjectTypes.find(sObjectType) != -1 ) {
				//Multi view Part must have a valid domain
				if( sObjectType == "AecbDbMvPart" ){
					Map mapEnt = ent.getAutoPropertyMap(arSKeys);
					if( arSValidConnectionDomains.find(mapEnt.getString("Connection Domain")) == -1 )continue;
				}
				//Valid one.. add it!
				_Entity.append(ent);
			}
		}
	}
}  
String sRemoveMEPObjects = T("Remove MEP objects");  	
//addRecalcTrigger(_kContext, sRemoveMEPObjects );  	
if( _kExecuteKey==sRemoveMEPObjects ){  	
	//Store the current MEP objects
	Entity arEntitiesToRemove[0];
	
	PrEntity ssE(T("Select the electrical MEP objects"), Entity());
	if( ssE.go() ){
		Entity arEnt[] = ssE.set();
		for( int e=0;e<arEnt.length();e++ ){
			Entity ent = arEnt[e];
			
			//Get the object type
			String sObjectType = ent.typeName();
			
			//Check the type. Must be one of the valid object types (see list at top of tsl)
			if( arSValidObjectTypes.find(sObjectType) != -1 ) {
				//Valid one.. add it!
				arEntitiesToRemove.append(ent);
			}
		}
	}

	Entity arNewSelectionOfEntities[0];
	for( int i=0;i<_Entity.length();i++ ){
		String sHandle = _Entity[i].handle();
		int bNeedsToBeRemoved = FALSE;
		for( int j=0;j<arEntitiesToRemove.length();j++ ){
			if( sHandle == arEntitiesToRemove[j].handle() ){
				bNeedsToBeRemoved = TRUE;
				break;
			}
		}
		
		if( !bNeedsToBeRemoved ){
			arNewSelectionOfEntities.append(_Entity[i]);
		}
	}
	_Entity.setLength(0);
	_Entity.append(arNewSelectionOfEntities);
} 

//Selected element
Entity entEl = _Entity[0];
Element el = (Element)entEl;
if( !el.bIsValid() ){
	eraseInstance();
	return;
}

//Filter beam direction
int nFilterBeamDirection = arSFilterDirection.find(sFilterBeamDirection,0);
//Filter sheet direction
int nFilterSheetDirection = arSFilterDirection.find(sFilterSheetDirection,0);

//All genBeams
GenBeam arGBmAll[] = el.genBeam();
//Filter genBeams
GenBeam arGBm[0];
for( int i=0;i<arGBmAll.length();i++ ){
	GenBeam gBm = arGBmAll[i];
	Beam bm = (Beam)gBm;
	Sheet sh = (Sheet)gBm;

	//filter beam directions
	if( bm.bIsValid() && nFilterBeamDirection > 0 ){
		if( 	(nFilterBeamDirection == 1 && bm.vecX().isPerpendicularTo(_ZW)) ||
			(nFilterBeamDirection == 2 && bm.vecX().isParallelTo(_ZW))
		){
			continue;
		}
	}
	//filter sheet directions
	if( sh.bIsValid() && nFilterSheetDirection > 0 ){
		if( 	(nFilterSheetDirection == 1 && sh.vecZ().isParallelTo(_ZW)) ||
			(nFilterSheetDirection == 2 && sh.vecZ().isPerpendicularTo(_ZW))
		){
			continue;
		}
	}

	
	//apply filtering
	if( 	(arSFBC.find(gBm.name("beamcode").token(0)) == -1) && 
		(arSFLabel.find(gBm.label()) == -1) && 
		(arSFLabel.find(gBm.hsbId()) == -1) && 
		(arSFLabel.find(gBm.material()) == -1))
	{
		arGBm.append(gBm);
	}
}

//Check if this tsl is already attached to this element
TslInst arTsl[] = el.tslInst();
for( int i=0;i<arTsl.length();i++ ){
	TslInst tsl = arTsl[i];
	if( tsl.scriptName() == _ThisInst.scriptName() && tsl.handle() != _ThisInst.handle() ){
		tsl.dbErase();
	}
	
	if( !bTextTslsPlaced && tsl.scriptName() == "Skanska-Text" ){
		Map mapTextTsl = tsl.map();
		if( mapTextTsl.hasInt("LinkedToMEP") ){
			tsl.dbErase();
		}
	}
}

//CoordSys of the element
CoordSys csEl = el.coordSys();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();
_Pt0 = csEl.ptOrg();

//Attributes
String strScriptName = "Skanska-Text"; // name of the script  	
Vector3d vecUcsX(vxEl);
Vector3d vecUcsY(vyEl);
Beam lstBeams[0];
Element lstElements[0];
Point3d lstPoints[0];
int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];

//CoordSys on front and back of element
CoordSys csFront(el.zone(10).coordSys());
CoordSys csBack(el.zone(-10).coordSys());

//Assign to element group
assignToElementGroup(el, TRUE, 0, 'I');

//Display settings
double dTextHeight = U(65);
//ConnectionBox
Display dpConnectionBox(nColorConnectionBox);
////Only display this in the front and back view on the element
//dpConnectionBox.addViewDirection(vzEl);
//dpConnectionBox.addViewDirection(-vzEl);
//Conduit
Display dpConduit(-1);
dpConduit.textHeight(dTextHeight);
Display dpTextConduit(-1);
dpTextConduit.textHeight(dTextHeight);
//dpConduit.addViewDirection(vzEl);
//dpConduit.addViewDirection(-vzEl);
//Fitting
Display dpFitting(nColorFitting);

//Get describing body of the element
//Thickness of the element
double dElH;
double dHBack;
double dHBeams;
double dHFront;
for(int i=-5;i<0;i++ ){
	dHBack += el.zone(i).dH();
}
dHBeams = el.zone(0).dH();
for(int i=1;i<6;i++ ){
	dHFront += el.zone(i).dH();
}
dElH = dHBack + dHBeams + dHFront;

//On dwg-open the thickness is probably 0... do a quick and dirty fix here..
if( dElH == 0 ){
	dElH = U(110);
}

//Body of the element
PLine plEl = el.plEnvelope();
plEl.transformBy(vzEl * dHFront);
Body bdEl(plEl, -vzEl * dElH);
bdEl.vis(2);
//Centroid point
Point3d ptMidEl = bdEl.ptCen();//LineSeg(el.segmentMinMax()).ptMid();
ptMidEl.vis();

//Go over all entities
for( int e=0;e<_Entity.length();e++ ){
	Entity ent = _Entity[e];
	
	//Cannot be the selected element
	if( ent.bIsKindOf(Element()) )continue;
	
	//Body of entity
	Body bdEnt = ent.realBody();
		
	//CoordSys of entity
	CoordSys csEnt = ent.coordSys();
	Vector3d vxEnt = csEnt.vecX();
	Vector3d vyEnt = csEnt.vecY();
	Vector3d vzEnt = csEnt.vecZ();
	csEnt.vis(2);
	
	//Get the object type
	String sObjectType = ent.typeName();
	
	//Get properties of the entity
	Map mapEnt = ent.getAutoPropertyMap();
	if( sObjectType == "AecbDbMvPart" ){
		if( arSValidConnectionDomains.find(mapEnt.getString("Connection Domain")) != -1 ){
			//Get the part name 
			Point3d ptDrill;
			Vector3d vDrill;
			Line lnEnt(csEnt.ptOrg(), vzEl);
			String sPartName = mapEnt.getString("Part Name");
			int nIndexPartName = arSPartName.find(sPartName);
			if( nIndexPartName == -1 ){
				reportWarning("\nPart name: "+sPartName+" is not know in the tsl: "+scriptName()+"!\nPlease add it to the list inside the tsl.\n\nIf you have questions contact hsbCAD - Anno Sportel (as@hsb-cad.com)");
				continue;
			}
			
			//Find the diameter of this part type
			double dDiameter = arDDiameter[nIndexPartName];
			int nDrawMode = _kDrawAsCurves;
			if( vzEl.dotProduct(vyEnt) < 0 ){//front of the wall
				nDrawMode = _kDrawFilled;
				
				ptDrill = lnEnt.intersect(Plane(csFront.ptOrg(), vzEl),0);
				vDrill = vzEl;
			}
			else{//back of the element
				ptDrill = lnEnt.intersect(Plane(csBack.ptOrg(), -vzEl),0);
				vDrill = -vzEl;
			}
			
			//Draw symbol
			if( dDiameter == U(80) ){//Two rings with diamteres: 80 & 50 mm (inner ring filled on front)
				PLine pl1(vyEnt);
				pl1.createCircle(csEnt.ptOrg(), vyEnt, .5*dDiameter);
				PLine pl2(vyEnt);
				pl2.createCircle(csEnt.ptOrg(), vyEnt, U(25));
				dpConnectionBox.draw(pl1);
				dpConnectionBox.draw(PlaneProfile(pl2), nDrawMode);
			}
			else{//One ring with diameter 70 mm (filled on front)
				PLine pl1(vyEnt);
				pl1.createCircle(csEnt.ptOrg(), vyEnt, .5*dDiameter);
				dpConnectionBox.draw(PlaneProfile(pl1), nDrawMode);
			}
			dpConnectionBox.draw(bdEnt);
			Drill drill(ptDrill - vDrill * U(50),ptDrill + vDrill * U(50), .5 * dDiameter);
			//Body(ptDrill - vDrill * U(50),ptDrill + vDrill * U(50), .5 * dDiameterDrill).vis();
			int nNrOfSheetsDrilled = drill. addMeToGenBeamsIntersect(arGBmAll);
		}
	}
	else if( sObjectType == "AecbDbConduit" || sObjectType == "AecbDbConduitFitting"){
		if( sObjectType == "AecbDbConduitFitting" && bSubtractFittings ){
			SolidSubtract ss(ent.realBody());
			int nNrOfGenBeamsDrilled = ss.addMeToGenBeamsIntersect(arGBm);
		}
	
		if( mapEnt.getString("Part Type") == "Transition" ){
			continue;
		}
	
		//Draw symbol
		double dDiameterConduit = mapEnt.getDouble("Connection Diameter");
		int nIndexDiameterConduit = arDDiameterConduit.find(dDiameterConduit);
		if( nIndexDiameterConduit == -1 ){
			reportNotice("\n\n-------------------------------------------\nMEP object number: "+e+"\n\n"+dDiameterConduit+" is not in the list of validf diameters of the tsl!\nPlease add it.\n\nIf you have questions please contact hsbCAD - Anno Sportel (as@hsb-cad.com).");
			continue;
		}
		
		PLine plEnt;
		if( sObjectType == "AecbDbConduit" ){
			
			int nColorConduit = arNColorConduit[nIndexDiameterConduit];
			int nColorTextConduit = arNColorTextConduit[nIndexDiameterConduit];
			String sTextConduit = arSTextConduit[nIndexDiameterConduit];
			dpConduit.color(nColorConduit);
			dpTextConduit.color(nColorTextConduit);
			double dLConduit = mapEnt.getDouble("Length");
			PLine plConduit(csEnt.ptOrg(), csEnt.ptOrg() + vxEnt * dLConduit);
			dpConduit.draw(plConduit);
			
			if( !bTextTslsPlaced && sTextConduit != "" ){				
				lstPropString.setLength(0);
				lstPropString.append(sTextConduit);
				lstPropString.append(sDimStyle);
				lstPropDouble.setLength(0);
				lstPropDouble.append(dTextHeight);
				lstPropInt.setLength(0);
				lstPropInt.append(nColorTextConduit);
				
				lstPoints.setLength(0);
				lstPoints.append(csEnt.ptOrg() + vxEnt * .5 * dLConduit);
				lstPoints.append(csEnt.ptOrg() + vxEnt * .5 * dLConduit + vxEl * dTextHeight);
				
				lstElements.setLength(0);
				lstElements.append(el);
				
				Map mapTextTsl;
				mapTextTsl.setInt("LinkedToMEP", TRUE);
				
				TslInst tsl;
				tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTextTsl );
			}
			//dpTextConduit.draw(sTextConduit, csEnt.ptOrg() + vxEnt * .5 * dLConduit, vxEl, vyEl, 1, 0, _kDevice);

			plEnt = plConduit;
			
			//Check exit direction
//			if( vxEnt.isParallelTo(vyEl) ){
//				//Exit is on top or bottom
//				continue;
//			}
		}
		else{
			double dPathAngle = mapEnt.getDouble("Path Angle");
			String sPartName = mapEnt.getString("Part Name");
			double dFactor = 5;
			if( sPartName == "Plastslang Boj" ){
				dFactor = 8;
			}
			Point3d ptEntCen = bdEnt.ptCen();
			int nRotationDirection = 1;
			if( vzEnt.dotProduct(vxEnt.crossProduct(vyEnt)) < 0 ){
				nRotationDirection = -1;
			}
			double dBendingRadiusFitting = dFactor * dDiameterConduit;
			
			PLine plFitting(csEnt.ptOrg() + vyEnt * dBendingRadiusFitting, csEnt.ptOrg() + vyEnt.rotateBy(nRotationDirection * dPathAngle, vzEnt) * dBendingRadiusFitting);
			dpFitting.draw(plFitting);
			
			plEnt = plFitting;
			
			//Check exit direction
			double d=abs(vxEnt.dotProduct(vyEl));
//			if( abs(vxEnt.dotProduct(vyEl)) < dEps ){
//				//Exit is on top or bottom
//				continue;
//			}
		}
			
		Body bdNotInCommon = bdEnt;
		double d0 = bdNotInCommon.volume();
bdNotInCommon.vis(1);
		bdNotInCommon.subPart(bdEl);
bdNotInCommon.vis(5);
double d = bdNotInCommon.volume();
double d1 = bdEnt.volume();

		double dDiameterDrill = arDDiameterDrill[nIndexDiameterConduit];
		double dLConduit = mapEnt.getDouble("Length");
		if( vxEnt.isParallelTo(_ZW) ){
			dLConduit += 2 * dExtendVerticalConduits;
		}
		if( (bdNotInCommon.volume() > 0) && ((bdEnt.volume() - bdNotInCommon.volume()) > dEps) && !vzEnt.isParallelTo(vzEl) ){
			Point3d ptDrill;
			Vector3d vDrill;
			
//			Point3d arPtPlEnt[] = plEnt.vertexPoints(TRUE);
//			if( arPtPlEnt.length() != 2 ){
//				reportNotice("Wrong amount of points in PLine that describes the MEP object");
//				continue;
//			}
//			Line lnEnt(arPtPlEnt[0], arPtPlEnt[1] - arPtPlEnt[0]);
			if( vzEl.dotProduct(bdNotInCommon.ptCen() - ptMidEl) > 0 ){//front of the wall
				//Mark hole with an X
				Point3d arPtDrill[] = plEnt.intersectPoints(Plane(csFront.ptOrg(), csFront.vecZ()));
				if( arPtDrill.length() == 0 ){
//					reportNotice("\nNo intersction found between line and plane"+e);
					continue;
				}
				ptDrill = arPtDrill[0];
//				ptDrill = lnEnt.intersect(Plane(csFront.ptOrg(), csFront.vecZ()),0);
				
				vDrill = vzEl;
				dpConduit.draw("X", ptDrill, vxEl, vyEl, -.5, 0);
			}
			else{//back of the element
				Point3d arPtDrill[] = plEnt.intersectPoints(Plane(csBack.ptOrg(), csBack.vecZ()));
				if( arPtDrill.length() == 0 ){
//					reportNotice("\nNo intersction found between line and plane"+e);
					continue;
				}
				ptDrill = arPtDrill[0];
//				ptDrill = lnEnt.intersect(Plane(csBack.ptOrg(), csBack.vecZ()),0);

				vDrill = -vzEl;
			}
			//Drill drill(ptDrill, vDrill * U(50), .5 * dDiameterDrill,0);
//			Drill drill(ptDrill - vDrill * U(50),ptDrill + vDrill * U(50), .5 * dDiameterDrill);
			Drill drill(csEnt.ptOrg() - vxEnt * dExtendVerticalConduits, csEnt.ptOrg() + vxEnt * dLConduit, .5 * dDiameterDrill);
			//Body(ptDrill - vDrill * U(50),ptDrill + vDrill * U(50), .5 * dDiameterDrill).vis();
			int nNrOfSheetsDrilled = drill. addMeToGenBeamsIntersect(arGBm);
		}
		else if( sObjectType == "AecbDbConduit" ){
			

			//Drill drill(ptDrill, vDrill * U(50), .5 * dDiameterDrill,0);
			Drill drill(csEnt.ptOrg() - vxEnt * dExtendVerticalConduits, csEnt.ptOrg() + vxEnt * dLConduit, .5 * dDiameterDrill);
			//Body(ptDrill - vDrill * U(50),ptDrill + vDrill * U(50), .5 * dDiameterDrill).vis();
			int nNrOfSheetsDrilled = drill. addMeToGenBeamsIntersect(arGBm);
		}
				
		Body bdInCommon = bdEnt;
		bdInCommon.intersectWith(bdEl);
	}
	else{
		//not possible to end up here at the moment
	}
}

//Set it to no after execution
sResetText.set(arSYesNo[1]);













#End
#BeginThumbnail










#End
