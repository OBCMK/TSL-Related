#Version 7
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
01.09.2008  -  version 0.6






#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 6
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
* date: 10.06.2008
* version 0.1:	Pilot version
* date: 19.06.2008
* version 0.2:	Also drill beams
*				Recalculate body of element
* version 0.3:	Remove logging
* version 0.4:	Remove 10 mm gap fro drilling
* date: 28.08.2008
* version 0.5:	Add check on volume of body
* date: 01.09.2008
* version 0.6:	Add 10 mm gap to drillings
*
*/

//Used to round numbers
double dEps(U(.1,"mm"));

//Valid MEP objects
String arSValidObjectTypes[] = {
	"AecbDbPipe",
	"AecbDbPipeFitting",
	"AecbDbMvPart"
};

//Valid connection domain
String arSValidConnectionDomains[] = {
	"Pipe_Component"
};

//Key to get connection domain out of auto property map
String arSKeys[] = {
	"Connection Domain"
};

//Gap on pipes
double dGapOnPipes = U(10);

//Insert
if(_bOnInsert){
	//Only one execution loop
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	//Select the elements
	PrEntity ssElements(T("Select the elements"), Element());
	Element arEl[0];
	if( ssElements.go() ){
		arEl.append(ssElements.elementSet());
	}
	
	//Select the MEP objects
	PrEntity ssMEP(T("Select the plumbing MEP objects"), Entity());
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
	
	Point3d arPt[0];
	GenBeam arGBm[0];
	Entity arEnt[0];
	
	for( int i=0;i<arEl.length();i++ ){
		Element el = arEl[i];
		double dHEl = el.dPosZOutlineFront() - el.dPosZOutlineBack();
		
		Body bdEl(el.plEnvelope(el.ptOrg() + el.vecZ() * el.dPosZOutlineFront()), el.vecZ() * dHEl, -1);
		if( bdEl.volume() < dEps )continue;

		Entity arIntersectingMEP[0];
		for( int j=0;j<arMEP.length();j++ ){
			Entity entMEP = arMEP[j];
			
			Body bdEntMEP = entMEP.realBody();
			if( bdEntMEP.volume() < dEps )continue;
			if( bdEl.hasIntersection(bdEntMEP) ){
				arIntersectingMEP.append(entMEP);
			}
		}
		
		arEnt.setLength(0);
		arEnt.append(el);
		arEnt.append(arIntersectingMEP);
		if( arEnt.length() > 1 ){//At least an element and a MEP object needed		
			TslInst thisTsl;
			thisTsl.dbCreate(sScriptName, vUcsX, vUcsY, arGBm, arEnt, arPt, arNPropInt, arDPropDouble, arSPropString);
		}
	}
		
	//Delete this one
	eraseInstance();
	return;
}

//Check the number of selected entities. Non of the arrays can be empty
if( _Entity.length() == 0 ){
	eraseInstance();
	return;
}

//Add recal triggers to the context menu
String sAddMEPObjects = T("Add MEP objects");  	
addRecalcTrigger(_kContext, sAddMEPObjects );  	
if( _kExecuteKey==sAddMEPObjects ){  	
	//Select the MEP objects
	PrEntity ssE(T("Select the plumbing MEP objects"), Entity());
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
addRecalcTrigger(_kContext, sRemoveMEPObjects );  	
if( _kExecuteKey==sRemoveMEPObjects ){  	
	//Store the current MEP objects
	Entity arEntitiesToRemove[0];
	
	PrEntity ssE(T("Select the plumbing MEP objects"), Entity());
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

//Check if this tsl is already attached to this element
TslInst arTsl[] = el.tslInst();
for( int i=0;i<arTsl.length();i++ ){
	TslInst tsl = arTsl[i];
	if( tsl.scriptName() == _ThisInst.scriptName() && tsl.handle() != _ThisInst.handle() ){
		tsl.dbErase();
	}
}

//CoordSys of the element
CoordSys csEl = el.coordSys();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();
_Pt0 = csEl.ptOrg();

//CoordSys on front and back of element
CoordSys csFront(el.zone(10).coordSys());
CoordSys csBack(el.zone(-10).coordSys());

//Assign to element group
assignToElementGroup(el, TRUE, 0, 'I');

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

	if( sObjectType == "AecbDbPipe" ){
		double dDiameterPipe = mapEnt.getDouble("Connection Diameter");
		double dInsulationThickness = mapEnt.getDouble("Insulation Thickness");
		double dLPipe = mapEnt.getDouble("Length");
		PLine plPipe(csEnt.ptOrg(), csEnt.ptOrg() + vxEnt * dLPipe);
			
		double dDiameterDrill = dDiameterPipe + 2 * dInsulationThickness + dGapOnPipes;

		Drill drill(csEnt.ptOrg() - vxEnt * U(1), csEnt.ptOrg() + vxEnt * (dLPipe + U(2)), .5 * dDiameterDrill);
		Body bdDrill = drill.cuttingBody();bdDrill.vis();
		int nNrOfSheetsDrilled = drill. addMeToGenBeamsIntersect(el.genBeam());
	}
	else{
		//not possible to end up here at the moment
	}
}













#End
#BeginThumbnail




#End
