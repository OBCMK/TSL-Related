#Version 8
#BeginDescription
Verison 2.91:KR:Feb 11 2010: Performace improvement in Nailline intersection checking at the end. Also PLine change into LineSeg for the naillines.
Verison 2.90:RL:Feb 1 2010: Looks at attached TSLs as early as possible
Version 2.89:RL:Jan 26 2010: Will return on element deleted
Version 2.88 Will delete existing milling lines from Element
Version 2.87 Changed routing to find if milling lines are needed on the Restricted OSB rule
Version 2.86 Revised map for miliing lines left and right on restricted size osb rule
Version 2.85 Added free split zones on the edge of openings
Version 2.84 Combined a change for the new window guards
Version 2.83 Will take fewer amounts of sheets when possible (12 ft wall issue)
Version 2.82 Check sheet edge before calculating nailline offset
Version 2.81 Bugfix for mirrored openings
Version 2.80 Revised Nailing for angled walls. Makes sure first and last stud are nailed with edge spacing
Version 2.79 See if standard OSB can get away with only ONE split
Verison 2.78 Work around for Wall Copy bug
Verison 2.77 changed T-PLY to TPLY
Verison 2.76 Added Top View display
Version 2.75 Will cleanup interffering naillines
Version 2.74 Will set sheeting material
Version 2.73 Will not set sheeting type to read only if wall is short
Version 2.72 Extented first and last sheet to use multiple increments till TRUE
Verison 2.71 Will remain on element when possible
Version 2.70 Will no longer router Med cabs called TIS_OPENING
Version 2.69 Takes all Stud like members
Version 2.68 Added some Ids for standard OSB
Version 2.67 OOPS
Version 2.66 Created a new Standard OSB type sheeting
Version 2.65 Was missing nails around openings close together
Version 2.64 Bugfix in Stapling
Version 2.63 Revised portions of the standard size osb rule
Version 2.62 Edited the finding of split points
Version 2.61
Verison 2.6 Added a property for stapling 1x framing over opening
Version 2.5 Upon re-construction it will now delete the TSL of the same name if it has been attached to the same wall
Version 2.42 Test Version ln 175
Version 2.42 Test Version ln 162
Version 2.41 Test Version
Version 2.4 Removed errors while construction is generating
Version 2.2 Added Stapling property for Horizontal members over and below openings
Version 2.1 Bugfix. Some sheets were too large
Version 2.0 Will update on first property change
Version 1.9 Jan.3 08, Updates when a new TSL is added
v1.8: 15-Agu-2007: David Rueda (dr@hsb-cad.com): Bugfix


v1.7: Randy Laplante (rl@hsb-cad.com): Removed error on short walls. Made door milling more robust
v1.6: David Rueda (dr@hsb-cad.com): Stapling will work in all events
v1.5: David Rueda (dr@hsb-cad.com): Added stapling.
v1.4: Randy Laplante (rl@hsb-cad.com): Added bigger tolerance in standard OSB rule
v1.3: Randy Laplante (rl@hsb-cad.com): New functionality: Right click context menu has 2 commands (Remove Splits & Redo splits from scratch). No More XML Creation
v1.2: Randy Laplante (rl@hsb-cad.com): Opening Mill more Robust. No milling at bottom of doors.
v1.1: Randy Laplante (rl@hsb-cad.com): Mill Opes, Rules created for left an rigth milling. Gap is a property
v1.0: Randy Laplante (rl@hsb-cad.com): Toll sheet splitting
*******************************************************************************************************
 COPYRIGHT
 ---------
 Copyright (C) 2007 by
 hsbSOFT N.V.
 NORTH AMERICA

 The program may be used and/or copied only with the written
 permission from hsbSOFT N.V., or in accordance with
 the terms and conditions stipulated in the agreement/contract
 under which the program has been supplied.
 All rights reserved.
*******************************************************************************************************









#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 2
#MinorVersion 91
#KeyWords Element;Sheet;Distribution
#BeginContents
//Units
Unit(1,"inch");
//Tolerance
double dTolerance=.01;

///////////////////////////////////////////////////////////////////////////////////////////////////// SHEET SPLITTING PROPERTIES /////////////////////////////////////////////////////////////////////////////////////////////////////
PropString prTitle1(0,"",T("SPLITTING PROPERTIES"));
prTitle1.setReadOnly(true);
String arSplittingType[]={T("STANDARD OSB"),T("RESTRICTED SIZE OSB"),T("T-PLY"),T("STANDARD OSB (OLD)")};
String arMaterialToApply[]={T("OSB"),T("OSB"),T("TPLY"),T("OSB")};
PropString psSplittingType(1,arSplittingType,T("Splitting Rule"));
psSplittingType.setDescription("\nStandard OSB: No Size restriction except for minimum sheet size." 
			+ "\nRestricted Size OSB: Will keep sheet sizes at 48, 32 and 16 inch in width."
			+ "\nT-Ply: Overlaps the sheeting by 3/4 inch.");
PropDouble pdMinSize( 0, U(8), T("Min. Sheet width"));
//PropDouble pdRefOffset ( 1, U(0), T("Offset for Reference Point"));
//PropDouble pdMaxOver ( 2, U(15), T("Max T-Ply Overlap"));
String sLR[] = { T("Left"), T("Right")};
PropString psLR( 2, sLR, T("Reference side"), 0);
String sNY[] = { T("No"), T("Yes")};
String sYN[] = { T("Yes"), T("No")};
PropString empty1(3,"",T(" "));
empty1.setReadOnly(TRUE);
PropDouble dPropGap(1,U(0),T("OSB Gap"));
PropDouble dSheeThick(2,U(0),"Set Sheeting Thick. If 0 will keep existing.");
PropString psOpening( 4, sYN, T("Allow Breaks on Opening Edges"));
PropDouble pdDistFromOpeSide( 3, U(4), T("If No, Minimum Dist. from Edge"));
PropString empty2(5,"",T("  "));
empty2.setReadOnly(TRUE);
PropString millOpe(6,sYN,T("Mill Openings"));
PropString ForceMillL(7,sYN,T("Force Milling Left"),1);
PropString ForceMillR(8,sYN,T("Force Milling Right"),1);
PropDouble dShortMill(4,U(7),T("Force Milling on Walls shorter than this Value"));
String arMillSide[]={T("Left"),T("Right")};
int arNSide[]={_kLeft,_kRight};
PropString sSideOpe(9,arMillSide,T("Mill Side for Openings"));
PropString sSideEdge(10,arMillSide,T("Mill Side for Edges"));
int nSideOpe = arNSide[arMillSide.find(sSideOpe,0)];
int nSideEdge = arNSide[arMillSide.find(sSideEdge,0)];
String arSTurn[]= {T("Against course"),T("With course")};
int arNTurn[]={_kTurnAgainstCourse, _kTurnWithCourse};
PropString sTurn(11,arSTurn,T("Turning direction"));
int nTurn = arNTurn[arSTurn.find(sTurn,0)];
PropInt nToolingIndex(0,0,T("Tooling index"));
String arSOShoot[]={T("No"),T("Yes")};
int arNOShoot[]={FALSE, TRUE};
PropString sOShoot(12,arSOShoot,T("Overshoot"));
int nOShoot = arNOShoot[arSOShoot.find(sOShoot,0)];

///////////////////////////////////////////////////////////////////////////////////////////////////// STAPLING PROPERTIES /////////////////////////////////////////////////////////////////////////////////////////////////////
PropString prTitle2(13,"",T("STAPLING PROPERTIES"));
prTitle2.setReadOnly(true);
PropDouble dEdgeSpacing(5,U(76.2,3),T("Edge spacing"));
PropDouble dFieldSpacing(6,U(152.4,6),T("Field spacing"));
PropDouble dMinOffSheetEdge(7,U(9.525,.375),T("Min. distance to sheathing edge"));
PropDouble dBmEndOff(8,U(19.05,.75),T("Distance to beam end "));
PropDouble dBmEdgeOff(9,U(19.05,.75),T("Distance to beam edge on normal beams"));
PropDouble dBmEdgeOffOpe(10,U(19.025,.75),T("Distance to beam edge on Opening beams"));
PropDouble dBmEdgeOffOpeTop2x(11,U(9.525,.375),T("Distance to 1x edge(Top of Opening)"));
PropDouble dTopOff(12,U(19.05,.75),T("Distance to beam edge on Top Plate"));
PropDouble dBottomOff(13,U(19.05,.75),T("Distance to beam edge on Bottom Plate"));
PropDouble dHorizontalSpacing(14,U(444.5,17.5),T("Max. horizontal spacing in multistud"));
int arUserZones[] = {1,2,3,4,5,6,7,8,9,10};
int arRealZones[] = {1,2,3,4,5,-1,-2,-3,-4,-5};
PropInt nUserZone(1, arUserZones,T("Sheeting Zone"),0);
// Convert the entered user zone i.e. 9 8 7 6-0-1 2 3 4 5 to the TSL zone -5 -4 -3 -2 -1-0-1 2 3 4 5
int nZoneIndex = arRealZones[arUserZones.find(nUserZone)];

//On insert
if(_bOnInsert){
	showDialogOnce();
	_Element.append(getElement(T("Select a Wall")));
}


if(_Element.length()!=1)	eraseInstance();


if(_bOnElementDeleted){
	return;
}

//Get Element
Element el=_Element[0];
//Fist check if this TSL has been inserted already
TslInst tslElAll[] = el.tslInstAttached();
for ( int i = 0; i < tslElAll.length(); i++)if ( tslElAll[i].scriptName() == _ThisInst.scriptName() && tslElAll[i] != _ThisInst ){
	eraseInstance();
	return;
}

//The TSL is necessary, collect data
ElementWallSF elSF=(ElementWallSF)el;
CoordSys csEl=el.coordSys();
_Pt0=csEl.ptOrg();
Vector3d vx=csEl.vecX();
Vector3d vy=csEl.vecY();
Vector3d vz=csEl.vecZ();
Wall w=(Wall)el;	
double dWallHeight=w.baseHeight();
Beam arBm[]=el.beam();	
Sheet arSh0[]=el.sheet(1);

Opening arOp[]=el.opening();
double dElH=w.baseHeight();
double dStudSpacing=elSF.spacingBeam();

//attach to the wall
assignToElementGroup(el,TRUE,0,'E');
setDependencyOnEntity(el);
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////// START SPLITTING TSL ////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

Plane plnElBase(el.ptOrg(),vy);

double dStdSheet=U(48.001);

Point3d ptStartSplit, ptEndSplit;
Vector3d vSplit;

String strContextSplit = "Remove splits", strContextNew = "Redo splits from scratch";

addRecalcTrigger(_kContext, strContextSplit);
addRecalcTrigger(_kContext, strContextNew);

if(arSh0.length()==0)return;



///Here we will recreate the sheets to be split. We do not want to regenerate the wall so we must create a new full sheet.
if( _kExecuteKey == strContextNew || _kExecuteKey == strContextSplit ||  _bOnDbCreated || _kNameLastChangedProp=="Splitting Rule" || _bOnElementConstructed ){
	if(arSh0.length()>0){
		double dT=arSh0[0].dH();
		String strMat=arSh0[0].material();
		String strName=arSh0[0].name();
		String strGrade=arSh0[0].grade();
		String strLayer=arSh0[0].layerName();
		int nColor=arSh0[0].color();
		
		//Find shape of sheet needed
		PlaneProfile ppNewSheet=arSh0[0].profShape();
		ppNewSheet.shrink(U(-1));
		
		for ( int i = 1; i < arSh0.length(); i++){
			Sheet sh=arSh0[i];
			PlaneProfile ppSh=sh.profShape();
			ppSh.shrink(U(-1));
			ppNewSheet.unionWith(ppSh);
			
			//erase the sheet
			sh.dbErase();
		}
		ppNewSheet.shrink(U(1));
		ppNewSheet.transformBy(el.vecZ()*0.5*dT);	

		//create new sheet
		Sheet shNew;shNew.dbCreate(ppNewSheet,dT);
		shNew.setMaterial(strMat);
		shNew.name(strGrade);
		shNew.name(strName);
		shNew.assignToLayer(strLayer);
		shNew.setColor(nColor);
		
		//Removed all old sheets from the element. add this one
		arSh0[0].dbErase();
		arSh0.setLength(0);
		arSh0.append(shNew);
	}
	else{
		reportWarning("\nNo Sheeting exists on zone 1 of Element " + el.number() );
	}
}

// KR: make sure to delete all attached ElemMill entities
Group grEl = el.elementGroup(); // get the elememts group
Entity arEnts[] = grEl.collectEntities(FALSE, ToolEnt(),_kModelSpace); // get all ToolEnt entities that belong to the element
// find out what ToolEnts are actually ElemMill == FREEZ == Hsb_EElementMill entities
for (int e=0; e<arEnts.length(); e++) {
      Entity ent = arEnts[e];
      String strEntType = ent.typeName();
      if (strEntType=="Hsb_EElementMill") {
            //reportMessage("\ndbErased "+strEntType+" from element "+el.number());
            ent.dbErase();
      }
}


int nMillLeft=0,nMillRigth=0;
int nFlipMill=1;
///Flipe the end milling if the referenc point is changed
if(psLR==sLR[1])nFlipMill=-1;


//Find furthest point left and right
Point3d arPtLR[0];
for ( int s = 0; s < arSh0.length(); s++){
	Sheet sh=arSh0[s];
	if(sh.bIsValid()){
		if( _bOnElementConstructed || _kNameLastChangedProp=="Set Sheeting Thick. If 0 will keep existing." ){//Reset thickness
			//if(dSheeThick>0)arSh0[s].setDH(dSheeThick);
			//else arSh0[s].setDH(el.zone(1).dH());
		}
		//se material name
		arSh0[s].setMaterial(arMaterialToApply[arSplittingType.find(psSplittingType)]);
		arPtLR.append(arSh0[s].plEnvelope().vertexPoints(TRUE));
	}
}

Point3d arPtLRSort[]=Line(el.ptOrg(),vx).orderPoints(arPtLR);
Point3d arPtDUSort[]=Line(el.ptOrg(),vy).orderPoints(arPtLR);
Plane plnShBase (arPtDUSort[0],el.vecY());
Point3d ptText = el.ptOrg();

if(psLR==sLR[0]){
	ptStartSplit=arPtLRSort[0].projectPoint(plnElBase,0);
	ptEndSplit=arPtLRSort[arPtLRSort.length()-1].projectPoint(plnElBase,0);
	vSplit=vx;
	//ptText=ptStartSplit;
}
else{
	ptEndSplit=arPtLRSort[0].projectPoint(plnElBase,0);
	ptStartSplit=arPtLRSort[arPtLRSort.length()-1].projectPoint(plnElBase,0);
	vSplit=-vx;
	//ptText=ptEndSplit;
}

Point3d arPtTopDownRSort[]=Line(el.ptOrg(),vy).orderPoints(arPtLR);
Point3d ptStartTop,ptEndTop;
for ( int i = 0; i< arPtTopDownRSort.length(); i++){
	Point3d pt=arPtTopDownRSort[i];
	int nStart=0,nEnd=0;
	if(abs(vx.dotProduct(pt-ptStartSplit))<U(.1) && nStart==0){
		ptStartTop=pt;
		nStart=1;
	}
	if(abs(vx.dotProduct(pt-ptEndSplit))<U(.1) && nEnd==0){
		ptEndTop=pt;
		nEnd=1;
	}
	if(nEnd==1 && nStart==1)break;
}
	
	
//Done with the points	


double dDepth=arSh0[0].dH();

int isTooShort=0;
//Check to see if it needs to be split
if(abs(vSplit.dotProduct(ptEndSplit-ptStartSplit))<dStdSheet){
//	psSplittingType.set(T("No Splits Needed"));
	//psSplittingType.setReadOnly(TRUE);
	isTooShort=1;
}

//Wall too short, will be milled on both sides
if(abs(vSplit.dotProduct(ptEndSplit-ptStartSplit))<=dShortMill){
	nMillLeft=1;
	nMillRigth=1;
}

//Set _Pt0 to Start End of wall Splits
_Pt0=ptStartSplit;


//Making array of Beams,Points to be used.
Point3d arPtSplits[0];

//List possible layout points
Point3d arPtLayout[0];


int isGableWall=0;
Beam arBmLeftToRight[]=vx.filterBeamsPerpendicularSort(arBm);
Beam arBmBotToTop[]=vy.filterBeamsPerpendicularSort(arBm);


for ( int i = 0; i < arBm.length(); i++){
	Beam bm=arBm[i];
	int arNSplitableTypes[]={ 84, _kTypeNotSet, _kSFStudLeft, _kSFStudRight, _kKingStud, _kSFSupportingBeam };// _kStud,_kBeam, _kSFJackUnderOpening,_kSFJackOverOpening, };//int arNSplitableTypes[]={_kSFStudLeft, _kSFStudRight, _kStud, _kKingStud, _kSFJackOverOpening, _kSFJackUnderOpening,_kBeam};
	String arIdsExclude[]={"96","95"};//not currently used
	//int nType=bm.type();
	//String str = bm.name(("type"));
	if(arNSplitableTypes.find(bm.type())==-1 && bm.vecX().isParallelTo(vy)){//bm.name(("type")).length()>2 &&
		if(bm.dD(vz)-U(0.1)<el.dBeamWidth())arPtSplits.append(bm.ptCen());
	}
	
	int arNAngleTypes[]={ _kSFAngledTPLeft, _kSFAngledTPRight};
	if(arNAngleTypes.find(bm.type())>-1)
		isGableWall=1;
		
	//Append layout points	
	if(bm.hsbId()=="105" || bm.hsbId()=="214" || bm.hsbId()=="99"|| bm.hsbId()=="84" || bm.hsbId()=="85") arPtLayout.append(bm.ptCen());
	else if(bm.hsbId()=="114") arPtLayout.append(bm.ptCen());
	//else if(bm.vecX().isParallelTo(el.vecY()))arPtLayout.append(bm.ptCen());
	
}	
//sort l;ayout points
arPtLayout=Line(el.ptOrg(),vSplit).orderPoints(arPtLayout);


//Create 2 list of doubles
//When applicable, anysplitting point will be allowed between these 2 points.
//Will be calculated from ptStartSplit
double dOpeSideNear[0],dOpeSideFare[0];

//These double will not allow breaks in between
double dNoBreakNear[0],dNoBreakFare[0];

for ( int ope = 0; ope < arOp.length(); ope++){		
	Opening op=arOp[ope];
	
	//To be removed
	OpeningSF opSF=(OpeningSF)op;
	
	CoordSys csOpe=op.coordSys();csOpe.vis(2);
	Point3d ptOp1=csOpe.ptOrg();
	Point3d ptOp2=csOpe.ptOrg()+csOpe.vecX()*op.width();	
	
	int arNTypesToUse[]={ _kOpening, _kWindow,_kDoor};
	
	//Do this part only if there are openings and the wall is not gable
	if(arNTypesToUse.find(op.openingType())>-1 && isGableWall==0){
		// Create a body in the center of the ope to get associated beams
		Point3d ptOpCen;ptOpCen.setToAverage(op.plShape().vertexPoints(TRUE));
		Point3d ptBodyBase=ptStartSplit+vSplit.dotProduct(ptOpCen-ptStartSplit)*vSplit;
		Body bdOp(ptBodyBase,ptBodyBase+dElH*vy,U(1.4));
		//This double will grow based on the beams found.
		double dGrow=op.height();
		
		for ( int bt = 0; bt < arBmBotToTop.length(); bt++){
			arBmBotToTop[bt].realBody().vis(6);
			if(arBmBotToTop[bt].realBody().hasIntersection(bdOp))
				dGrow=dGrow+arBmBotToTop[bt].dD(vy);	
		}
		/*
		//Make some free to split areas left and right of opening
		Point3d arPtOpeLR[]={ptOp1,ptOp2};
		arPtOpeLR=Line(el.ptOrg(),el.vecX()).orderPoints(arPtOpeLR);
		Body bdOpL(arPtOpeLR[0],el.vecX(),el.vecY(),el.vecZ(),U(12),U(12),U(16),-1,1,0),bdOpR(arPtOpeLR[1],el.vecX(),el.vecY(),el.vecZ(),U(12),U(12),U(16),1,1,0);
		
		Point3d arPtLf[0],arPtRt[0];
		String strModL,strModR;
		for(int lf=arBmLeftToRight.length()-1;lf>-1;lf--){
			Beam bm=arBmLeftToRight[lf];
			if(bm.realBody().hasIntersection(bdOpL)){
				if(bm.module().length()>1 && arPtLf.length()==0){
					strModL=bm.module();
					arPtLf.append(bm.realBody().extremeVertices(-el.vecX()));
					continue;
				}
				else if(bm.module()==strModL){
					arPtLf.append(bm.realBody().extremeVertices(-el.vecX()));
					continue;
				}
				else break;
			}
			if(arPtLf.length()>0)break;
		}
		for(int rt=0;rt<arBmLeftToRight.length();rt++){
			Beam bm=arBmLeftToRight[rt];
			if(bm.realBody().hasIntersection(bdOpR)){
				if(bm.module().length()>1 && arPtRt.length()==0){
					strModR=bm.module();
					arPtRt.append(bm.realBody().extremeVertices(el.vecX()));
					continue;
				}
				else if(bm.module()==strModR){
					arPtRt.append(bm.realBody().extremeVertices(el.vecX()));
					continue;
				}
				else break;
			}
			if(arPtRt.length()>0)break;
		}
		
		
		if(arPtLf.length()>0){
			dOpeSideNear.append(vx.dotProduct(arPtLf[arPtLf.length()-1]+U(0.5)*el.vecX()-el.ptOrg()));
			dOpeSideFare.append(vx.dotProduct(arPtLf[0]+U(0.01)*el.vecX()-el.ptOrg()));
		}
		if(arPtRt.length()>0){
			dOpeSideNear.append(vx.dotProduct(arPtRt[0]-U(0.01)*el.vecX()-el.ptOrg()));
			dOpeSideFare.append(vx.dotProduct(arPtRt[arPtRt.length()-1]-U(0.5)*el.vecX()-el.ptOrg()));
		}
		*/
		
		
		//Check height of all pieces and compare with wall height	
		if(dGrow >= (dElH-U(3))){
			//it is a valid opening where a split can reside any where
			double dAjust=0;
			if(psOpening==sYN[1])dAjust=pdDistFromOpeSide;

			double dOp1=vx.dotProduct(ptOp1-el.ptOrg());
			double dOp2=vx.dotProduct(ptOp2-el.ptOrg());
			if(dOp1<dOp2){
				dOpeSideNear.append(dOp1+dAjust);
				dOpeSideFare.append(dOp2-dAjust);
			}
			else{
				dOpeSideNear.append(dOp2+dAjust);
				dOpeSideFare.append(dOp1-dAjust);
			}	
		}
	}
	//Find the no break areas beside opes if necessary
	if(psOpening==sYN[1]){
		//append double for first side
		dNoBreakNear.append(vSplit.dotProduct((ptOp1-pdDistFromOpeSide*vSplit)-ptStartSplit));
		dNoBreakFare.append(vSplit.dotProduct((ptOp1+pdDistFromOpeSide*vSplit)-ptStartSplit));

		//Append doubles for second side
		dNoBreakNear.append(vSplit.dotProduct((ptOp2-pdDistFromOpeSide*vSplit)-ptStartSplit));
		dNoBreakFare.append(vSplit.dotProduct((ptOp2+pdDistFromOpeSide*vSplit)-ptStartSplit));
	}
	//Mill Opes if needed
	if(millOpe==sYN[0] && isGableWall==0){
		PLine plOpe=op.plShape();
		Point3d arVPPl[]=plOpe.vertexPoints(TRUE);
		CoordSys csOp=op.coordSys();
		
		int nSideFlip=1;
		
		int nDoor=0;
		for ( int v=0; v<arVPPl.length(); v++){
			double dd=el.vecY().dotProduct(arVPPl[v]-el.ptOrg());
			if(dd<U(1)){
				nDoor=1;
				break;
			}
		}
		if(nDoor==1){
			//nSideFlip=1;
			
			double dW=op.width();
			double dH=op.height();
			
			OpeningSF opSF=(OpeningSF)op;
			
			
			
			double dOffset=0;
			
			if(opSF.bIsValid()){
				dW+=opSF.dGapSide();
				dH+=opSF.dGapTop();
				dOffset+=opSF.dGapSide();
			}
			PLine plOpRec;
			plOpRec.addVertex(csOp.ptOrg().projectPoint(plnShBase,0)-dOffset*csOp.vecX());
			plOpRec.addVertex(csOp.ptOrg()-dOffset*csOp.vecX()+dH*csOp.vecY());
			plOpRec.addVertex(csOp.ptOrg()+dW*csOp.vecX()+dH*csOp.vecY());
			plOpRec.addVertex(csOp.ptOrg().projectPoint(plnShBase,0)+dW*csOp.vecX());
			plOpRec.setNormal(csOp.vecZ());
			
			ElemMill millOp(1, plOpRec, dDepth, nToolingIndex, nSideFlip*nSideOpe, nTurn, nOShoot);
			el.addTool(millOp);
		}
		else{			
			OpeningSF opSF=(OpeningSF)op;
			
			String arProps[0];arProps.append("Style");
			Map map = opSF.getAutoPropertyMap(arProps);
			
			String strStylName=map.getString("Style"); strStylName.makeUpper();
			
			if(strStylName != "TIS_OPENING")
			{
				if(!csOp.vecZ().isCodirectionalTo(el.vecZ()) && !csOp.vecX().isCodirectionalTo(el.vecX()))nSideFlip=-1;
				if(csOp.vecZ().isCodirectionalTo(el.vecZ()) && csOp.vecX().isCodirectionalTo(el.vecX()))nSideFlip=-1;
			
				ElemMill millOp(1, plOpe, dDepth, nToolingIndex, nSideFlip*nSideOpe, nTurn, nOShoot);
				el.addTool(millOp);	
			}
		}
	}	
}

Point3d arPtSplitsFiltered[0];
//Remove none splitting points.
if(dNoBreakNear.length()>0){
	for ( int i = 0; i < arPtSplits.length(); i++){
		double dDist=vSplit.dotProduct(arPtSplits[i]-ptStartSplit);
		int nAppend=1;
		for ( int d = 0; d < dNoBreakNear.length(); d++){
			double dd1=dNoBreakNear[d]; double dd2=dNoBreakFare[d]; 
			if(dDist>dNoBreakNear[d] && dDist<dNoBreakFare[d]){
				nAppend=0;
				break;
			}
		}
		if(nAppend==1)arPtSplitsFiltered.append(arPtSplits[i]);
	}
}
else{
	arPtSplitsFiltered.append(arPtSplits);
}		

if(_bOnDebug){
	//Display split Points 
	Display dp5(5),dp3(2),dp1(1);
	for ( int i = 0; i < arPtSplitsFiltered.length(); i++){
		//arPtSplitsFiltered[i].vis(5);
		PLine pl1(arPtSplitsFiltered[i]+U(2)*vy,arPtSplitsFiltered[i]-U(2)*vy);
		PLine pl2(arPtSplitsFiltered[i]+U(2)*vx,arPtSplitsFiltered[i]-U(2)*vx);
		dp5.draw(pl1);
		dp5.draw(pl2);
	}
	for ( int b = 0; b < dNoBreakNear.length(); b++){
		PLine pl(ptStartSplit+U(12)*vy+dNoBreakNear[b]*vSplit,ptStartSplit+U(12)*vy+dNoBreakFare[b]*vSplit);
		dp1.draw(pl);
		dp1.textHeight(U(2));
		dp1.draw("No Break Area",pl.ptMid(),vx,vy,0,2);
		pl.vis(1);
	}
	for ( int n = 0; n < dOpeSideNear.length(); n++){
		PLine pl(el.ptOrg()+U(8)*vy+dOpeSideNear[n]*vx,el.ptOrg()+U(8)*vy+dOpeSideFare[n]*vx);
		dp3.draw(pl);
		dp3.textHeight(U(2));
		dp3.draw("Free To Break Area",pl.ptMid(),vx,vy,0,2);
		pl.vis(3);
	}
}
		
Display dp(arSh0[0].color());
dp.textHeight(U(1.5));
PLine pl; pl.createCircle(ptStartSplit,vy,U(3));
//dp.draw(pl);
dp.draw("Sheet Split TSL",ptText,el.vecX(),el.vecY(),1.2,1.2);

double dR=U(0.5);
dp.textHeight(dR);
Point3d ptShDisp=el.ptOrg()+el.vecX()*dR-el.vecZ()*dR;
PLine plC;
plC.createCircle(ptShDisp,el.vecY(),dR);
dp.draw(plC);
dp.draw("S",ptShDisp,el.vecX(),-el.vecZ(),0,0);


////These are the points to Split for sheeting type 0 and 1
//Point3d arPtTrueSplits[0];
double dStartToEnd=vSplit.dotProduct(ptEndSplit-ptStartSplit);
double arDTrueSplits[0];
Map map;

if( isTooShort==0 && (_bOnElementConstructed || _bOnRecalc || _bOnInsert || _kExecuteKey == strContextNew || _bOnDbCreated || _kNameLastChangedProp=="Splitting Rule")){
//if(TRUE){

	//Clear Map
	map.removeAt("StartSplit"+ _ThisInst.handle(),0);
	map.removeAt("EndSplit"+ _ThisInst.handle(),0);
	
///////////////////////////////////////////////////////////////////////////
//Sheeting Type 0 Splitting//arPtLayout
///////////////////////////////////////////////////////////////////////////
if(psSplittingType==arSplittingType[0]){//Standard OSB
	Point3d ptRef=ptStartSplit,ptRef2=ptEndSplit;
	int nDone=0;
	int nCount=0;
	int nSkip=0;
	double arDTrueSplitsSTD[0];
	
	if(dStartToEnd<=dStdSheet + U(0.00001))nDone=1;
	else if(dStartToEnd<=2*dStdSheet + U(0.00001)){
			//we might get away with 1 split
			for(int lt2=0;lt2<arPtLayout.length();lt2++){
				double d1=vSplit.dotProduct(arPtLayout[lt2]-ptRef);
				double d2=vSplit.dotProduct(ptRef2-arPtLayout[lt2]);
				if(d1>pdMinSize && 
					d2>pdMinSize && 
					d1<dStdSheet &&
					d2<dStdSheet){
					
					nDone=1;		
					arDTrueSplitsSTD.append(d1);
					arDTrueSplitsSTD.append(d2);	
					break;
				}
			}
		}

	
	while(nDone==0){
		
		//These will be the final layout point values
		int bHasCutSheetFinal;
		double arDAllDoubles[0];
		Point3d arAllPts[0];
		double dAverageSheetSize;
		
		int nFirstScenarioDone=0;
		
		if(nFirstScenarioDone==0)
		{
	
			//Add ramdom points to the layout points if too low
			if(arPtLayout.length()<3 && dOpeSideNear.length()>0)
			{
				Point3d pt=ptStartSplit;
				for(int u=0;u<32;u++)
				{
					pt.transformBy(vSplit*U(0.75));
					arPtLayout.append(pt);
				}
			}
			
		
			//See if standard Sheets based on a layout point will work
			for(int y=0;y<arPtLayout.length();y++)
			{
				arPtLayout[y].vis(3);
				
				Point3d ptL=arPtLayout[y],ptR=arPtLayout[y];ptL.vis(4);
				Point3d arPtSet[0];
				arPtSet.append(ptStartSplit);
				arPtSet.append(ptEndSplit);
				arPtSet.append(ptL);
				
				int bDoL=TRUE,bDoR=TRUE;
				//do left side
				while(bDoL)
				{
					ptL.transformBy(dStdSheet*-vSplit);
					if(vSplit.dotProduct(ptStartSplit-ptL) * vSplit.dotProduct(ptEndSplit-ptL) < 0)
					{
						arPtSet.append(ptL);
					}
					else bDoL=FALSE;
				}
				//do right side
				while(bDoR)
				{
					ptR.transformBy(dStdSheet*vSplit);
					if(vSplit.dotProduct(ptStartSplit-ptR) * vSplit.dotProduct(ptEndSplit-ptR) < 0)
					{
						arPtSet.append(ptR);ptR.vis(1);
					}
					else bDoR=FALSE;
				}
				
				//order the set
				arPtSet=Line(el.ptOrg(),vSplit).orderPoints(arPtSet);
				
				if(arPtSet.length()==0)continue;
				
				
				//////////////////////////////////////////////////////////
				//Got our list of points
				///////////////////////////////////////
				
				
				
				//All sheet widths
				double dShWdtAll[0];
				//first and last sheet
				double dFirst,dLast;
				//
				int bAsCutSheet=FALSE;
				//
				int bIsGoodPt=FALSE;
				
				for(int y2=0;y2<arPtSet.length()-2;y2++)
				{
					Point3d pt1=arPtSet[y2],pt2=arPtSet[y2+1];
					double dSize=vSplit.dotProduct(pt2-pt1);
					double dSizeFromStart=vSplit.dotProduct(pt2-ptStartSplit);
					
					//Is it too small at the begining?
					if(y2==0 && dSize<pdMinSize)
					{
						//hmm, try to move it
						int bBadPoint=TRUE;
						
						double dNewSize=U(0);
						double dAdd=U(0);
						
						while(bBadPoint)
						{
							pt2.transformBy(vSplit*dStudSpacing);
							
							dNewSize=vSplit.dotProduct(pt2-pt1);
							dAdd+=dStudSpacing;
							
							//Cant be done... too large now
							if(dNewSize >dStdSheet)
							{
								pt2.transformBy(-vSplit*dStudSpacing);
								bBadPoint=FALSE;
								break;
							}
							for (int y3=0; y3< arPtSplitsFiltered.length(); y3++)
							{
								//Check if a splitting point is close
								double dDistPt1=vSplit.dotProduct(arPtSplitsFiltered[y3]-pt2);
						
								if(dDistPt1 < U(0.5) && dDistPt1 > U(-0.5))
								{
									bBadPoint=FALSE;
									break;
								}
							}
						}
						arPtSet[y2+1]=pt2;
						dSize=dNewSize;
						dSizeFromStart+=dAdd;
						bAsCutSheet=TRUE;
					}
					//Is it too small at the end?
					if(y2==arPtSet.length()-3 && vSplit.dotProduct(arPtSet[y2+2]-pt2)<pdMinSize)
					{
						//hmm, try to move it
						int bBadPoint=TRUE;
						
						double dNewSize=U(0);
						double dAdd=U(0);
						
						while(bBadPoint)
						{
							pt1.transformBy(-vSplit*dStudSpacing);
							
							dNewSize=vSplit.dotProduct(pt2-pt1);
							dAdd+=dStudSpacing;
							
							//Cant be done... too large now
							if(dNewSize >dStdSheet)
							{
								pt1.transformBy(vSplit*dStudSpacing);
								bBadPoint=FALSE;
								break;
							}
							for (int y3=0; y3< arPtSplitsFiltered.length(); y3++)
							{
								//Check if a splitting point is close
								double dDistPt1=vSplit.dotProduct(arPtSplitsFiltered[y3]-pt2);
						
								if(dDistPt1 < U(0.5) && dDistPt1 > U(-0.5))
								{
									bBadPoint=FALSE;
									break;
								}
							}
						}
						arPtSet[y2]=pt1;
						dSize-=dNewSize;
						dSizeFromStart-=dAdd;
						bAsCutSheet=TRUE;
					}
					
					//do not inclued the last double (sheet size)
					if(y2!=arPtSet.length()-1)	dShWdtAll.append(dSize);
					
					///Here we check if this point is possible
					///////////////////////////////////////
					
					bIsGoodPt=FALSE;
					
					//check splitting points
					for (int y3=0; y3< arPtSplitsFiltered.length(); y3++)
					{
						//Check if a splitting point is close
						double dDistPt1=vSplit.dotProduct(arPtSplitsFiltered[y3]-pt2);
						
						if(dDistPt1 < U(0.5) && dDistPt1 > U(-0.5))
						{
							bIsGoodPt=TRUE;
							break;
						}
					}
					
					//Check if it falls in a free to split zone
					for (int y4=0; y4< dOpeSideNear.length(); y4++)
					{
						if(dSizeFromStart > dOpeSideNear[y4] && dSizeFromStart <= dOpeSideFare[y4])
						{
							bIsGoodPt=TRUE;
							break;
						}	
					}
					
					//////////////////////////////////
					//Cannot be done
					if(!bIsGoodPt)break;
				}
				//////////////////////////////////
				//Cannot be done
				if(!bIsGoodPt)
				{
					nFirstScenarioDone=1;
					continue;
				}		
				else{
					double dCurrentAverage;
					for (int y5=0; y5< dShWdtAll.length(); y5++)
					{
						if(abs(dShWdtAll[y5]-U(48))<U(0.125))dCurrentAverage+=3;
						if(abs(dShWdtAll[y5]-U(24))<U(0.125))dCurrentAverage+=1;
						if(abs(dShWdtAll[y5]-U(16))<U(0.125))dCurrentAverage+=1;
						if(abs(dShWdtAll[y5]-U(32))<U(0.125))dCurrentAverage+=1.5;	
					}
						
						
					//see if is better than other scenario
					if(arAllPts.length()==0 ||
						bHasCutSheetFinal && !bAsCutSheet || 
						bHasCutSheetFinal && dCurrentAverage>dAverageSheetSize ||
						arAllPts.length()>arPtSet.length()
						)
					{
						bHasCutSheetFinal=bAsCutSheet;
						arDAllDoubles=dShWdtAll;
						arAllPts=arPtSet;
						dAverageSheetSize=dCurrentAverage;
					}
					nFirstScenarioDone=1;			
				}	
			}
		}
		
		//End of first scenario
		
		
		
			
		if(arDAllDoubles.length()>0)
		{
			nDone=1;
			arDTrueSplits.append(arDAllDoubles);
			break;
		}
		
		//Add a count to make sure it does not go in endless loop
		nCount=nCount+1;
		if(nCount>20){
			arDTrueSplits.setLength(0);
			reportMessage("\nWall " + el.number()+ " has unsplit sheeting.");
			nDone=1;
			break;
		}
			
		//Add the first double
		if(nSkip==0)arDTrueSplitsSTD.append(dStdSheet);
		nSkip=0;
		
		//This double is the current total widths
		double dCurrentSTD=0;//arDTrueSplitsSTD[arDTrueSplitsSTD.length()-1];
		int nKeepGoing=1;
		
		for (int s=0; s< arDTrueSplitsSTD.length(); s++){
			dCurrentSTD+=arDTrueSplitsSTD[s];
		}
		double dd1=dStartToEnd-dCurrentSTD;
		
		//Check if it is on end of panel. If so, stop.
		if(dStartToEnd <= dCurrentSTD){
			nDone=1;
			arDTrueSplitsSTD.removeAt((arDTrueSplitsSTD.length()-1));
			nKeepGoing=0;
			break;
		}
		else if(dd1>0 && dd1< pdMinSize){//adjust last value if needed.
			arDTrueSplitsSTD.append(arDTrueSplitsSTD[arDTrueSplitsSTD.length()-1]-(pdMinSize-dd1));
			arDTrueSplitsSTD.removeAt((arDTrueSplitsSTD.length()-2));
			dCurrentSTD-=(pdMinSize-dd1);
			nSkip=1;
			nKeepGoing=0;
		}
		
		//Check if it falls in a free to split zone
		for (int f=0; f< dOpeSideNear.length(); f++){
			if(dCurrentSTD > dOpeSideNear[f] && dCurrentSTD <= dOpeSideFare[f]){
				nKeepGoing=0;
				break;
			}	
		}	
		
		//Find the best senario
		if(nKeepGoing==1){
			
			//double dSub=0;
			//if(arDTrueSplitsSTD.length()>1)dSub=arDTrueSplitsSTD[arDTrueSplitsSTD.length()-2];
			
			double dDistToPt=0;
			for (int i=0; i< arPtSplitsFiltered.length(); i++){
				//Check if point exceeds panel end
				double dDistPt1=vSplit.dotProduct(arPtSplitsFiltered[i]-ptRef);
				if(int(dDistPt1*100) == int(dCurrentSTD*100)){
					dDistToPt=dDistPt1;
					break;
				}
				else if(dDistPt1 <= dCurrentSTD+U(0.01)  &&  dDistPt1 > dDistToPt){
					dDistToPt=dDistPt1;
					nKeepGoing=0;	
				}
			}
			if(nDone==0 && dDistToPt>0){

				double dOtherSheet=arDTrueSplitsSTD[arDTrueSplitsSTD.length()-1]-U(16);

				if(dOtherSheet>U(8))
				{
					arDTrueSplitsSTD.append(dOtherSheet);
					arDTrueSplitsSTD.removeAt((arDTrueSplitsSTD.length()-2));
				}
			}
		}		
	}
	if(nDone==1){
		arDTrueSplits.append(arDTrueSplitsSTD);
	}
}



///////////////////////////////////////////////////////////////////////////
//Sheeting Type 1 Splitting
///////////////////////////////////////////////////////////////////////////
//reference int used for first point.
int nFirstPoint=0;

if(psSplittingType==arSplittingType[1]){//Restricted Size OSB
	int nDone=0;
	int nCount=0;
	
	//Tolerance to find split points
	double dTolerance=U(1);

	double dWCollection[0];
	int nSizeTypeUsed[0];
		
	double arDStdSize[]={U(48),U(32),U(16)};
		
	while(nDone==0){
		
		//////////////////////////////////////////////////////////////////////////////////////////////////
		//////////////////////////////////////////////////////////////////////////////////////////////////		
		//These will be the final layout point values
		int bHasCutSheetFinal;
		double arDAllDoubles[0];
		Point3d arAllPts[0];
		double dAverageSheetSize;

		int nFirstScenarioDone=0;
		
		if(nFirstScenarioDone==0)
		{
	
			//Add ramdom points to the layout points if too low
			if(arPtLayout.length()<3 && dOpeSideNear.length()>0)
			{
				Point3d pt=ptStartSplit;
				for(int u=0;u<32;u++)
				{
					pt.transformBy(vSplit*U(0.75));
					arPtLayout.append(pt);
				}
			}
			
		
			//See if standard Sheets based on a layout point will work
			for(int y=0;y<arPtLayout.length();y++)
			{
				arPtLayout[y].vis(3);
				
				Point3d ptL=arPtLayout[y],ptR=arPtLayout[y];ptL.vis(4);
				Point3d arPtSet[0];
				arPtSet.append(ptStartSplit);
				arPtSet.append(ptEndSplit);
				arPtSet.append(ptL);
				
				int bDoL=TRUE,bDoR=TRUE;
				//do left side
				while(bDoL)
				{
					ptL.transformBy(dStdSheet*-vSplit);
					if(vSplit.dotProduct(ptStartSplit-ptL) * vSplit.dotProduct(ptEndSplit-ptL) < 0)
					{
						arPtSet.append(ptL);
					}
					else bDoL=FALSE;
				}
				//do right side
				while(bDoR)
				{
					ptR.transformBy(dStdSheet*vSplit);
					if(vSplit.dotProduct(ptStartSplit-ptR) * vSplit.dotProduct(ptEndSplit-ptR) < 0)
					{
						arPtSet.append(ptR);ptR.vis(1);
					}
					else bDoR=FALSE;
				}
				
				//order the set
				arPtSet=Line(el.ptOrg(),vSplit).orderPoints(arPtSet);
				
				if(arPtSet.length()==0)continue;
				
				
				//////////////////////////////////////////////////////////
				//Got our list of points
				///////////////////////////////////////
				
				
				
				//All sheet widths
				double dShWdtAll[0];
				//first and last sheet
				double dFirst,dLast;
				//
				int bAsCutSheet=FALSE;
				//
				int bIsGoodPt=FALSE;
				
				for(int y2=0;y2<arPtSet.length()-2;y2++)
				{
					Point3d pt1=arPtSet[y2],pt2=arPtSet[y2+1];
					double dSize=vSplit.dotProduct(pt2-pt1);
					double dSizeFromStart=vSplit.dotProduct(pt2-ptStartSplit);
					
					//Is it too small at the begining?
					if(y2==0 && dSize<pdMinSize)
					{
						//hmm, try to move it
						int bBadPoint=TRUE;
						
						double dNewSize=U(0);
						double dAdd=U(0);
						
						while(bBadPoint)
						{
							pt2.transformBy(vSplit*dStudSpacing);
							
							dNewSize=vSplit.dotProduct(pt2-pt1);
							dAdd+=dStudSpacing;
							
							//Cant be done... too large now
							if(dNewSize >dStdSheet)
							{
								pt2.transformBy(-vSplit*dStudSpacing);
								bBadPoint=FALSE;
								break;
							}
							for (int y3=0; y3< arPtSplitsFiltered.length(); y3++)
							{
								//Check if a splitting point is close
								double dDistPt1=vSplit.dotProduct(arPtSplitsFiltered[y3]-pt2);
						
								if(dDistPt1 < U(0.5) && dDistPt1 > U(-0.5))
								{
									bBadPoint=FALSE;
									break;
								}
							}
						}
						arPtSet[y2+1]=pt2;
						dSize=dNewSize;
						dSizeFromStart+=dAdd;
						bAsCutSheet=TRUE;
					}
					//Is it too small at the end?
					if(y2==arPtSet.length()-3 && vSplit.dotProduct(arPtSet[y2+2]-pt2)<pdMinSize)
					{
						//hmm, try to move it
						int bBadPoint=TRUE;
						
						double dNewSize=U(0);
						double dAdd=U(0);
						
						while(bBadPoint)
						{
							pt1.transformBy(-vSplit*dStudSpacing);
							
							dNewSize=vSplit.dotProduct(pt2-pt1);
							dAdd+=dStudSpacing;
							
							//Cant be done... too large now
							if(dNewSize >dStdSheet)
							{
								pt1.transformBy(vSplit*dStudSpacing);
								bBadPoint=FALSE;
								break;
							}
							for (int y3=0; y3< arPtSplitsFiltered.length(); y3++)
							{
								//Check if a splitting point is close
								double dDistPt1=vSplit.dotProduct(arPtSplitsFiltered[y3]-pt2);
						
								if(dDistPt1 < U(0.5) && dDistPt1 > U(-0.5))
								{
									bBadPoint=FALSE;
									break;
								}
							}
						}
						arPtSet[y2]=pt1;
						dSize-=dNewSize;
						dSizeFromStart-=dAdd;
						bAsCutSheet=TRUE;
					}
					
					//do not inclued the last double (sheet size)
					if(y2!=arPtSet.length()-1)	dShWdtAll.append(dSize);
					
					///Here we check if this point is possible
					///////////////////////////////////////
					
					bIsGoodPt=FALSE;
					
					//check splitting points
					for (int y3=0; y3< arPtSplitsFiltered.length(); y3++)
					{
						//Check if a splitting point is close
						double dDistPt1=vSplit.dotProduct(arPtSplitsFiltered[y3]-pt2);
						
						if(dDistPt1 < U(0.5) && dDistPt1 > U(-0.5))
						{
							bIsGoodPt=TRUE;
							break;
						}
					}
					
					//Check if it falls in a free to split zone
					for (int y4=0; y4< dOpeSideNear.length(); y4++)
					{
						if(dSizeFromStart > dOpeSideNear[y4] && dSizeFromStart <= dOpeSideFare[y4])
						{
							bIsGoodPt=TRUE;
							break;
						}	
					}
					
					//////////////////////////////////
					//Cannot be done
					if(!bIsGoodPt)break;
				}
				//////////////////////////////////
				//Cannot be done
				if(!bIsGoodPt)
				{
					nFirstScenarioDone=1;
					continue;
				}		
				else{
					double dCurrentAverage;
					for (int y5=0; y5< dShWdtAll.length(); y5++)
					{
						if(abs(dShWdtAll[y5]-U(48))<U(0.125))dCurrentAverage+=3;
						if(abs(dShWdtAll[y5]-U(24))<U(0.125))dCurrentAverage+=0;
						if(abs(dShWdtAll[y5]-U(16))<U(0.125))dCurrentAverage+=1;
						if(abs(dShWdtAll[y5]-U(32))<U(0.125))dCurrentAverage+=1.5;	
					}
						
						
					//see if is better than other scenario
					if(arAllPts.length()==0 ||
						bHasCutSheetFinal && !bAsCutSheet || 
						bHasCutSheetFinal && dCurrentAverage>dAverageSheetSize ||
						arPtSet.length()<arAllPts.length())
					{
						bHasCutSheetFinal=bAsCutSheet;
						arDAllDoubles=dShWdtAll;
						arAllPts=arPtSet;
						dAverageSheetSize=dCurrentAverage;
					}
					nFirstScenarioDone=1;			
				}	
			}
		}
		
		//End of first scenario
		
		
		
		if(arDAllDoubles.length()>0)
		{
			nDone=1;
			arDTrueSplits.append(arDAllDoubles);
			break;
		}
		

		//////////////////////////////////////////////////////////////////////////////////////////////////
		//////////////////////////////////////////////////////////////////////////////////////////////////
		
		
		//Add a count to make sure it does not go in endless loop
		nCount=nCount+1;
		if(nCount>40){
			arDTrueSplits.setLength(0);
			reportMessage("\nWall " + el.number()+ " has unsplit sheeting.");
			nDone=1;
			break;
		}
		//Will return if this is TRUE
		int nReturn=0;
		
		///Take this sheet size to find next point////////////////////////////////////////
		//double dCurrentSize=arDStdSize[0];
		
		int nLCollection=dWCollection.length();
		if(nSizeTypeUsed.length() > nLCollection){
			//Check if this has tried all 3 types
			if(nSizeTypeUsed[nLCollection]==arDStdSize.length()-1){
				dWCollection.removeAt(nLCollection-1);
				nSizeTypeUsed.insertAt(nLCollection,0);
				nReturn=1;
			}
			else{
				///Take the value in array and add 1
				//dCurrentSize=arDStdSize[nSizeTypeUsed[nLCollection]+1];
				//nSizeTypeUsed.insertAt(nLCollection,nSizeTypeUsed[nLCollection]+1);
				dWCollection.append(arDStdSize[nSizeTypeUsed[nLCollection]+1]);				
				nSizeTypeUsed.insertAt(nLCollection,nSizeTypeUsed[nLCollection]+1);
				nSizeTypeUsed.removeAt(nSizeTypeUsed.length()-1);
			}
		}
		else{
			//Remove the dWCollection later if it fails
			dWCollection.append(arDStdSize[0]);
			nSizeTypeUsed.append(0);
		}
		
		if(nReturn==0){
			
			double dCollectionSum=0;
			for (int d=0; d< dWCollection.length(); d++){
				 dCollectionSum +=dWCollection[d];
			}
			
			//Reference items
			Point3d ptRef=ptStartSplit+vSplit*dCollectionSum;
			//ptRef.vis(7);
			///This is the first point
			if(dWCollection.length()==1){
				int nKeepGoing=1;
				
				double dBiggestValue=0;
				//For first point, will take the furthest away. if none, then will chack for free splitting zones
				for (int i=0; i< arPtSplitsFiltered.length(); i++){
					double dDistPt=vSplit.dotProduct(arPtSplitsFiltered[i]-ptStartSplit);
					if(dDistPt<dCollectionSum+U(0.0001) && dDistPt>dBiggestValue){
						dBiggestValue=dDistPt;
					}
				}
				int nFoundNext2=0;
				for (int f=0; f< dOpeSideNear.length(); f++){
					double dRef=vx.dotProduct(ptRef-el.ptOrg());
					if(dRef > dOpeSideNear[f] && dRef < dOpeSideFare[f]){
						nFoundNext2=1;
						break;
					}	
				}
				
				if(dBiggestValue>pdMinSize){
					dCollectionSum=dBiggestValue;
					dWCollection.removeAt(0);
					dWCollection.insertAt(0,dBiggestValue);
					if(dBiggestValue<arDStdSize[2]){
						nSizeTypeUsed.insertAt(0,2);
						nSizeTypeUsed.removeAt(1);
					}
				}
				else if(nFoundNext2==1){
					//dWCollection.append(arDStdSize[0]);
					//nSizeTypeUsed.append(0);
				}
				else{//we've got a problem...
						//will need to split at clossest point to ptStartSplit
						//and split the first sheet at the end coming back from that point
					//reportWarning("\nProblem");
					if(dOpeSideNear.length()>0){
						dWCollection.removeAt(0);
					}
					else{
						if(psLR==sLR[1])psLR.set(sLR[0]);	
						else psLR.set(sLR[1]);
						Point3d ptStartTemp=ptStartSplit;
						dWCollection.setLength(0);
						nSizeTypeUsed.setLength(0);
						vSplit=-vSplit;
						ptStartSplit=ptEndSplit;
						ptEndSplit=ptStartTemp;
					}
				}
			}
			else{
				//Find the proper splitting points for the rest of the wall
				//First, does it exceed the end point of the wall?
				double dElL=vSplit.dotProduct(ptEndSplit-ptStartSplit);
				double dDistFromEndPt=vSplit.dotProduct(ptEndSplit-ptRef);
				double dMin= pdMinSize;
				if(dDistFromEndPt < dMin){
					if(dDistFromEndPt<U(0.01)){
						//reportWarning("\n"+ dElL + "\n" + (dCollectionSum-dWCollection[dWCollection.length()-1]));
						if(dElL-(dCollectionSum-dWCollection[dWCollection.length()-1])<pdMinSize){
							dWCollection.removeAt(nLCollection-1);
						}
						else{
							nDone=1;
							dWCollection.removeAt(nLCollection);
						}
					}
					else{
						//nDone=1;
						dWCollection.removeAt(nLCollection-1);///removed -1
					}
				}
				///Look for the next point
				else{
					int nFoundNext=0;
					for (int i=0; i< arPtSplitsFiltered.length(); i++){
						double dDistPt=abs(vSplit.dotProduct(arPtSplitsFiltered[i]-ptRef));
						if(dDistPt<=dTolerance){
							//This point is good
							nFoundNext=1;
							break;
						}
					}
					//Check free to split ares
					int nFoundNext2=0;
					for (int f=0; f< dOpeSideNear.length(); f++){
						double dRef=vx.dotProduct(ptRef-el.ptOrg());
						if(dRef > dOpeSideNear[f] && dRef < dOpeSideFare[f]){
							nFoundNext2=1;
							break;
						}	
					}
					if(nFoundNext==0 && nFoundNext2==0 ){
						dWCollection.removeAt(nLCollection);
					}	
				}				
			}
		}
	}
	arDTrueSplits.append(dWCollection);
}

////////////////////////////////////////////////////////////

///////////////////////////////////////////////////////////////////////////
//Sheeting Type 2 Splitting
///////////////////////////////////////////////////////////////////////////
double dFirstSheet=U(48);

if(psSplittingType==arSplittingType[2]){//T-Ply
	
	double dElL=vSplit.dotProduct(ptEndSplit-ptStartSplit);
	
	double defaultGap=U(0.75);
	
	for (int i=0; i< arPtSplitsFiltered.length(); i++){
		arPtSplitsFiltered[i].transformBy((defaultGap/2*-1)*vSplit);
	}

	
	
	
	int nDone=0;
	int nCount=0;
	int nFlipped=0;

	while(nDone==0){
		//Add a count to make sure it does not go in endless loop
		nCount=nCount+1;
		if(nCount>40){
			arDTrueSplits.setLength(0);
			reportMessage("\nWall " + el.number()+ " has unsplit sheeting.");
			nDone=1;
			break;
		}
		
		double dCollectionSum=0;
		Point3d ptRef=ptStartSplit;
		for (int i=0; i< arDTrueSplits.length(); i++){
			ptRef.transformBy(arDTrueSplits[i]*vSplit);
			dCollectionSum +=arDTrueSplits[i];
		}
		//Standard Double to start from
		double dDistToPt=0;
		//ptRef.vis(1);
		int nKeepGoing=1;
		
		//Do first point
		if(arDTrueSplits.length()==0){
			for (int i=0; i< arPtSplitsFiltered.length(); i++){
				//Check if point exceeds panel end
				double dDistPt1=vSplit.dotProduct(arPtSplitsFiltered[i]-ptRef);
				if(dDistPt1 <= (dFirstSheet+U(0.1)) && dDistPt1 > dDistToPt && dDistPt1>pdMinSize){
					dDistToPt=dDistPt1;
					if(int(dDistPt1)==int(dFirstSheet))break;
				}
			}
			//Check if falls on a free to split zone
			if(dDistToPt==0){
				for (int f=0; f< dOpeSideNear.length(); f++){
					double dToStart=vx.dotProduct((ptRef+dStdSheet*vSplit)-el.ptOrg());
					double dd1=dOpeSideNear[f],dd2=dOpeSideFare[f];
					if(dToStart > dOpeSideNear[f] && dToStart < dOpeSideFare[f]){
						dDistToPt=dStdSheet;
						nKeepGoing=0;
						break;
					}
				}	
			}
			if(dDistToPt>0){
				//Found a point
				arDTrueSplits.append(dDistToPt);
			}
			else{
				
				if(psLR==sLR[1])psLR.set(sLR[0]);
				else psLR.set(sLR[1]);
				Point3d ptStartTemp=ptStartSplit;
				vSplit=-vSplit;
				ptStartSplit=ptEndSplit;
				ptEndSplit=ptStartTemp;
				arDTrueSplits.setLength(0);
				dFirstSheet=U(48);
			}
		}
		else{//Next points
			//Check if falls on a free to split zone
			for (int f=0; f< dOpeSideNear.length(); f++){
				double dToStart=vx.dotProduct((ptRef+dStdSheet*vSplit)-el.ptOrg());
				double dd1=dOpeSideNear[f],dd2=dOpeSideFare[f];
				if(dToStart > dOpeSideNear[f] && dToStart < dOpeSideFare[f]){
					dDistToPt=dStdSheet;
					nKeepGoing=0;
					break;
				}	
			}
			//Check if it is on end of panel
			double dDistPtEnd = vSplit.dotProduct(ptEndSplit-ptRef);
			
			if(dDistPtEnd<pdMinSize){
				if(dFirstSheet > (pdMinSize+U(16.5))){
					dFirstSheet=arDTrueSplits[0]-U(1);//dFirstSheet-U(16);
					arDTrueSplits.setLength(0);
					nKeepGoing=0;
				}
				else{
					reportWarning("\n"+ "An Error has occured when splitting \n sheets on Panel " + el.number()
					+ "\nPlease check Sheets and send drawing to rl@hsb-cad.com");
				}
			}
			else if(dDistPtEnd <= (dStdSheet+U(0.0001))){
				nDone=1;
				nKeepGoing=0;
				break;
			}
			//Find the best senario
			if(nKeepGoing==1){
				for (int i=0; i< arPtSplitsFiltered.length(); i++){
					ptRef.vis(5);
					//Check if point exceeds panel end
					double dDistPt1=vSplit.dotProduct(arPtSplitsFiltered[i]-ptRef);
					if(abs(abs(dDistPt1) - dStdSheet) < U(0.4) && dDistPt1>0){//dDistPt1 > dDistToPt && dDistPt1>pdMinSize){
						dDistToPt=dStdSheet;
						break;
					}
				}
			}
			if(nDone==0 && dDistToPt>0){
				arDTrueSplits.append(dDistToPt);
				//ptRef+=vSplit*dDistToPt;
			}
			else{
				if(arDTrueSplits.length()!=0){
					if(dFirstSheet > (pdMinSize+U(16.5))){
						dFirstSheet=arDTrueSplits[0]-U(1);//dFirstSheet-U(16);
						arDTrueSplits.setLength(0);
					}
					else{
						if(nFlipped==0){//Flip and try from the other side of the wall
							if(psLR==sLR[1])psLR.set(sLR[0]);
							else psLR.set(sLR[1]);
							Point3d ptStartTemp=ptStartSplit;
							vSplit=-vSplit;
							ptStartSplit=ptEndSplit;
							ptEndSplit=ptStartTemp;
							arDTrueSplits.setLength(0);
							nFlipped=1;
						}
						else{//Flip it again but this time make minimum sheet size to 0
							if(psLR==sLR[1])psLR.set(sLR[0]);
							else psLR.set(sLR[1]);
							Point3d ptStartTemp=ptStartSplit;
							vSplit=-vSplit;
							ptStartSplit=ptEndSplit;
							ptEndSplit=ptStartTemp;
							arDTrueSplits.setLength(0);
							pdMinSize.set(0);
							reportMessage("\nWall "+el.number()+" has set the minimum sheet size to 0");
						}	
					}
				}
			}
		}
	}
}
///////////////////////////////////////////////////////////////////////////
//Sheeting Type 3 Splitting// OLD
///////////////////////////////////////////////////////////////////////////
if(psSplittingType==arSplittingType[3])
{//Standard OSB
	Point3d ptRef=ptStartSplit;
	int nDone=0;
	int nCount=0;
	int nSkip=0;
	double arDTrueSplitsSTD[0];
	
	if(dStartToEnd<=dStdSheet + U(0.00001))nDone=1;
	
	while(nDone==0){
		//Add a count to make sure it does not go in endless loop
		nCount=nCount+1;
		if(nCount>20){
			arDTrueSplits.setLength(0);
			reportMessage("\nWall " + el.number()+ " has unsplit sheeting.");
			nDone=1;
			break;
		}
			
		//Add the first double
		if(nSkip==0)arDTrueSplitsSTD.append(dStdSheet);
		nSkip=0;
		
		//This double is the current total widths
		double dCurrentSTD=0;//arDTrueSplitsSTD[arDTrueSplitsSTD.length()-1];
		int nKeepGoing=1;
		
		for (int s=0; s< arDTrueSplitsSTD.length(); s++){
			dCurrentSTD+=arDTrueSplitsSTD[s];
		}
		double dd1=dStartToEnd-dCurrentSTD;
		
		//Check if it is on end of panel. If so, stop.
		if(dStartToEnd <= dCurrentSTD){
			nDone=1;
			arDTrueSplitsSTD.removeAt((arDTrueSplitsSTD.length()-1));
			nKeepGoing=0;
			break;
		}
		else if(dd1>0 && dd1< pdMinSize){//adjust last value if needed.
			arDTrueSplitsSTD.append(arDTrueSplitsSTD[arDTrueSplitsSTD.length()-1]-(pdMinSize-dd1));
			arDTrueSplitsSTD.removeAt((arDTrueSplitsSTD.length()-2));
			dCurrentSTD-=(pdMinSize-dd1);
			nSkip=1;
			nKeepGoing=0;
		}
		
		//Check if it falls in a free to split zone
		for (int f=0; f< dOpeSideNear.length(); f++){
			if(dCurrentSTD > dOpeSideNear[f] && dCurrentSTD <= dOpeSideFare[f]){
				nKeepGoing=0;
				break;
			}	
		}	
		
		//Find the best senario
		if(nKeepGoing==1){
			
			//double dSub=0;
			//if(arDTrueSplitsSTD.length()>1)dSub=arDTrueSplitsSTD[arDTrueSplitsSTD.length()-2];
			
			double dDistToPt=0;
			for (int i=0; i< arPtSplitsFiltered.length(); i++){
				//Check if point exceeds panel end
				double dDistPt1=vSplit.dotProduct(arPtSplitsFiltered[i]-ptRef);
				if(int(dDistPt1*100) == int(dCurrentSTD*100)){
					dDistToPt=dDistPt1;
					break;
				}
				else if(dDistPt1 <= dCurrentSTD+U(0.01)  &&  dDistPt1 > dDistToPt){
					dDistToPt=dDistPt1;
					nKeepGoing=0;	
				}
			}
			if(nDone==0 && dDistToPt>0){
				arDTrueSplitsSTD.append(dDistToPt-(dCurrentSTD-(arDTrueSplitsSTD[arDTrueSplitsSTD.length()-1])));
				arDTrueSplitsSTD.removeAt((arDTrueSplitsSTD.length()-2));
			}
		}		
	}
	if(nDone==1){
		arDTrueSplits.append(arDTrueSplitsSTD);
	}
}
}
/////////////////////////////////////////////////////////////////////////
Point3d ptRefSplits=ptStartSplit;
//_Map=Map();

//if(_kExecuteKey == "Split the sheets"){
if(_bOnInsert || _bOnElementConstructed || _kExecuteKey == strContextNew  ||  _bOnDbCreated || _kNameLastChangedProp=="Splitting Rule"){
	double dTempAdd=0;
	for (int i=0; i< arDTrueSplits.length(); i++){
		dTempAdd+=arDTrueSplits[i];
		//Add to Map
	
		if(i==0){
			_Map.setDouble("StartSplit"+ _ThisInst.handle(), arDTrueSplits[i]);
			//reportWarning("\nStart = " + arDTrueSplits[i] + "\nKey = " + "StartSplit"+ _ThisInst.handle());
		}

		if(i==arDTrueSplits.length()-1){
			_Map.setDouble("EndSplit"+ _ThisInst.handle(), dStartToEnd-dTempAdd);
			//reportWarning("\nEnd = " + (dStartToEnd-dTempAdd));
		}
		
		
		ptRefSplits+=arDTrueSplits[i]*vSplit;
		double dGap= dPropGap;
		if(psSplittingType==arSplittingType[2])dGap = U(0.75)*-1;
		
		Sheet arSh[]=el.sheet();
		Plane plaLoop ( ptRefSplits, vSplit);
		for ( int c = 0; c < arSh.length(); c++){
			arSh[c].dbSplit( plaLoop, dGap);
			arSh[0].setSubMap("SheetMill",_Map);
		}
	}
	if(arDTrueSplits.length()==0 && isTooShort==0)				
		reportMessage("\n"+ "An Error has occured when splitting sheets on Panel " + el.number()
					+ "\n	Please check Sheets, Stud Spacing and send drawing to rl@hsb-cad.com with an exaplanation");
}

if(_bOnDebug){
	for (int i=0; i< arDTrueSplits.length(); i++){
		ptRefSplits+=(arDTrueSplits[i])*vSplit;
		ptRefSplits.vis(4);
	
		Display dpSplit(2);
		PLine pl1(ptRefSplits+U(2)*vy,ptRefSplits-U(2)*vy);
		PLine pl2(ptRefSplits+U(2)*vx,ptRefSplits-U(2)*vx);
		dpSplit.draw(pl1);
		dpSplit.draw(pl2);
		
		if(psSplittingType==arSplittingType[2]){
			//ptRefSplits.transformBy(U(0.75)/2*-vSplit);
			PLine pl3(ptRefSplits-U(0.75)/2*vSplit+U(20)*vy,ptRefSplits+U(0.75)/2*vSplit+U(20)*vy);
			dpSplit.draw(pl3);
		}	
	}
}

//Find the map of the sheets
Sheet arShMap[]=el.sheet();
for ( int s = 0; s < arShMap.length(); s++){
	Map mapSh=arShMap[s].subMap("SheetMill");
	if(mapSh.length()>0){
		_Map=mapSh;
		break;
	}
}

double dS,dE;
if(_Map.hasDouble("StartSplit"+ _ThisInst.handle())>-1){
	 dS=_Map.getDouble("StartSplit"+ _ThisInst.handle());
	
}
if(_Map.hasDouble("EndSplit"+ _ThisInst.handle())>-1){
	dE=_Map.getDouble("EndSplit"+ _ThisInst.handle());
}
//reportWarning("\nStart = " +dS + "\nEnd = " +dE);

if(psSplittingType==arSplittingType[1]){
	int arDStdSize[]={48,32,16};
	for(int i = 0;i<arDStdSize.length(); i++){
		if(abs(arDStdSize[i]-dS)>U(0.01))nMillLeft=1;
		if(abs(arDStdSize[i]-dE)>U(0.01))nMillRigth=1;
	}
}
if( ForceMillL==sYN[0])nMillLeft=1;
if( ForceMillR==sYN[0])nMillRigth=1;




//Milling
//Left

if(nMillLeft==1){
	PLine plL(ptStartSplit,ptStartTop);
	plL.setNormal(el.vecZ());
	ElemMill millLeft(1, plL, dDepth, nToolingIndex, nFlipMill*nSideEdge, nTurn, nOShoot);
	el.addTool(millLeft);
}
//Right
if(nMillRigth==1){
	PLine plR(ptEndTop,ptEndSplit);
	plR.setNormal(el.vecZ());
	ElemMill millRigth(1, plR, dDepth, nToolingIndex, nFlipMill*nSideEdge, nTurn, nOShoot);
	el.addTool(millRigth);
}

//////////////////////////////////////////////////////////////////////////////////////////////////////////////////// END SPLITTING TSL ////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

//////////////////////////////////////////////////////////////////////////////////////////////////////////////////// START NAILING TSL ////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	Beam arBmAll[]=el.beam();
	String srIdsIgnored[]={"776","777","778"};
	
	//Make sure it touches the proper face
	for(int i = arBmAll.length()-1; i > -1;i--){
		double dSizeZ=arBmAll[i].dD(el.vecZ())/2;
		double dDist=abs(el.vecZ().dotProduct(el.ptOrg()-arBmAll[i].ptCen()));	

		if(abs(dDist-dSizeZ)>U(0.125) || !arBmAll[i].bIsValid() || srIdsIgnored.find(arBmAll[i].hsbId())>-1 ){
			arBmAll.removeAt(i);
			continue;
		}
	}
	
	Beam arBmVertical[]=vx.filterBeamsPerpendicularSort(arBmAll);
	Beam arBmHorizontal[]=vy.filterBeamsPerpendicularSort(arBmAll);
	Beam arBmHeaders[0], arBmCripples[0];
	Beam arBmTopPlates[0],  bmTop, bmBottom;
	Beam arBmInModule[0];
	Sheet arSh[]  = el.sheet();
	
	String arFirstLastVerticalHandle[0];
	if(arBmVertical.length()>0){
		arFirstLastVerticalHandle.append(arBmVertical[0].handle());
		arFirstLastVerticalHandle.append(arBmVertical[arBmVertical.length()-1].handle());
	}
	//Nailing type
	String sOSB="OSB";
	String sTPLY="TPLY";
	String sShMaterial;

	if(arSplittingType.find(psSplittingType)==0 || arSplittingType.find(psSplittingType)==1 || arSplittingType.find(psSplittingType)==3){
		sShMaterial=sOSB;
	}
	else if(arSplittingType.find(psSplittingType)==2){
		sShMaterial=sTPLY;
	}
	else{
		reportError(T("Problem setting sheeting material, tsl will stop stapling. Please contact David Rueda: dr@hsb-cad.com\n psSplittingType="+psSplittingType));
		return;
	}
	LineSeg plAllNailinesToCheck[0];
	int arBOnEdge[0];//same length as plAllNailinesToCheck
	LineSeg plAllEdgeNailines[0];
	LineSeg plAllFieldNailines[0];
	// No sheets then nothing to do.
	if (arSh.length()==0){
		eraseInstance();
		return;	
	}
	// Remove all current nail lines from the selected zone.
	NailLine arCurrentNailLines[] = el.nailLine(nZoneIndex );
	for(int i = 0; i < arCurrentNailLines.length();i++){
		arCurrentNailLines[i].dbErase();	
	}
	
	Sheet arShToNail[0];
	for( int i=0;i<arSh.length();i++ ){
		Sheet sh = arSh[i];
		if( sh.myZoneIndex()==nZoneIndex ){
			arShToNail.append(sh);
		}
	}
	if( arShToNail.length() == 0 )return; //Stop executing script if length of sheets to nail is zero.
	
	//TOP & BOTTOM PLATES
	//Searching extreme points of all sheetings
	Point3d ptAllShLeft, ptAllShRight, ptAllShTop, ptAllShBottom;
	ptAllShLeft=csEl.ptOrg()+vx*U(50000,200);
	ptAllShRight=csEl.ptOrg();
	ptAllShBottom=csEl.ptOrg()+vy*U(50000,200);
	ptAllShTop=csEl.ptOrg();
	
	for( int j=0;j<arShToNail.length();j++ ){
		Sheet sh = arShToNail[j];
		Body bdSh = sh.realBody();
		Point3d ptShExtreme[]=bdSh.extremeVertices(vx);
		if(ptShExtreme.length()==0)return;
		Point3d ptShLeft = ptShExtreme[0];
		Point3d ptShRight = ptShExtreme[ptShExtreme.length()-1];
		ptShExtreme=bdSh.extremeVertices(vy);
		Point3d ptShTop = ptShExtreme[ptShExtreme.length()-1];	
		Point3d ptShBottom = ptShExtreme[0];
		//Finding points
		//Highest point
		if(ptAllShTop.Z()<ptShTop.Z()){
			ptAllShTop=ptShTop;
		}	
		//Lowest point
		if(ptAllShBottom.Z()>ptShBottom.Z()){
			ptAllShBottom=ptShBottom;
		}
		//Most Left point
		if(abs(vx.dotProduct(csEl.ptOrg()-ptAllShLeft))>abs(vx.dotProduct(csEl.ptOrg()-ptShLeft))){
			ptAllShLeft=ptShLeft;
		}
		//Most Right point
		if(abs(vx.dotProduct(csEl.ptOrg()-ptAllShRight))<abs(vx.dotProduct(csEl.ptOrg()-ptShRight))){
			ptAllShRight=ptShRight;
		}
	}

	int bBottomFound, bTopFound;
	for(int i=0; i<arBmAll.length();i++){
		Beam bm = arBmAll[i];
		
		//Reseting all beams map
		Map mapReset;
		mapReset.setInt("Nailed",0);
		bm.setSubMap("Status",mapReset);
	
		Body bdBm = bm .envelopeBody();
		Point3d ptFrom = bdBm.ptCen() - vx * (.5 * bdBm.lengthInDirection(vx));
		Point3d ptTo = bdBm.ptCen() + vx * (.5 * bdBm.lengthInDirection(vx));	
		
		if(bm.type() == _kSFBottomPlate&&!bBottomFound){
			bmBottom=bm;
			bBottomFound=TRUE;
			
			//Realign to most left and right points of all sheetings
			ptFrom+=vx*vx.dotProduct(ptAllShLeft-ptFrom);
			ptTo+=vx*vx.dotProduct(ptAllShRight-ptTo);
			
			//Check if sheeting is bigger than bottom plate (UNDO LAST ACTION)
			//Left side
			if(abs(vx.dotProduct(ptFrom-bmBottom.ptCen()))>bmBottom.solidLength()*.5){
				ptFrom = bdBm.ptCen() - vx * (.5 * bdBm.lengthInDirection(vx));
			}
			//Right side
			if(abs(vx.dotProduct(ptTo-bmBottom.ptCen()))>bmBottom.solidLength()*.5){
				ptTo = bdBm.ptCen() + vx * (.5 * bdBm.lengthInDirection(vx));				
			}
			
			//Realigning offset in vy
			//Respect minimal ofsset to nailing from sheeting edge
			if(dBottomOff>=dMinOffSheetEdge){
				ptFrom+= vy * (.5 * bmBottom.dD(vy)-dBottomOff);
				ptTo+= vy * (.5 * bmBottom.dD(vy)-dBottomOff);		
			}
			else{
				ptFrom+= vy * (.5 * bmBottom.dD(vy)-dMinOffSheetEdge);
				ptTo+= vy * (.5 * bmBottom.dD(vy)-dMinOffSheetEdge);		
			}
			
			if(vy.dotProduct(ptFrom-ptAllShBottom)>=dMinOffSheetEdge){//Check if nailing will be placed on bottom plate
				PLine plToNailOnBottom(ptFrom, ptTo);
				
				//Checking openings (when opening "touches" bottom beam, this must not be nailed
				Opening Op[]=el.opening();
				for(int j=0;j<Op.length();j++){//Loop for every opening		
					PLine plOp=Op[j].plShape();
					Body bdOp(plOp,el.vecZ()*U(1000,40),0);
					double dSearch=U(12,.5);//Distance to move opening's body  to find beams arround it
					
					//Bottom search
					bdOp.transformBy(-vy*dSearch);
					Body bdBm=bmBottom.envelopeBody();
					if(bdOp.hasIntersection(bdBm)){
						Point3d ptExtremesVXOp[]=bdOp.extremeVertices(vx);
						Point3d ptLeftOp=ptExtremesVXOp[0];
						ptLeftOp+=vy*vy.dotProduct(ptFrom-ptLeftOp)+vz*vz.dotProduct(ptFrom-ptLeftOp);
						Point3d ptRightOp=ptExtremesVXOp[ptExtremesVXOp.length()-1];
						ptRightOp+=vy*vy.dotProduct(ptFrom-ptRightOp)+vz*vz.dotProduct(ptFrom-ptRightOp);
						plToNailOnBottom.addVertex(ptLeftOp);
						plToNailOnBottom.addVertex(ptRightOp);
					}
				}
				//Nail every valid segment on bottom beam (defined in LineSeg plToNailOnBottom)
				Point3d ptToNailOnBottom[]=plToNailOnBottom.vertexPoints(FALSE);
				Line ln(_Pt0,vx);
				ptToNailOnBottom=ln.orderPoints(ptToNailOnBottom);
	
				//Respect minimal ofsset to nailing from sheeting edge
				double dXOffsetOnBottomEnds;
				if(dBmEndOff>=dMinOffSheetEdge){
					dXOffsetOnBottomEnds=dBmEndOff;
				}
				else{
					dXOffsetOnBottomEnds=dMinOffSheetEdge;
				}
				
				for(int j=0;j<ptToNailOnBottom.length()-1;j++){
					Point3d ptFromInBottom=ptToNailOnBottom[j]+vx*dXOffsetOnBottomEnds;
					Point3d ptToInBottom=ptToNailOnBottom[j+1]-vx*dXOffsetOnBottomEnds;			
					LineSeg pl(ptFromInBottom,ptToInBottom);
					plAllNailinesToCheck.append(pl);
					arBOnEdge.append(1);
					plAllEdgeNailines.append(pl);
					j++;
				}
			}
		}
	
		if(bm.type() == _kSFTopPlate){//Getting all top plates		
			arBmTopPlates.append(bm);
		}
		
		if(bm.type() == _kHeader){
			arBmHeaders.append(bm);		
		}
		
		if(bm.type() == _kSFJackUnderOpening || bm.type() == _kSFJackOverOpening ){
			arBmCripples.append(bm);		
		}			
	}
	
	//Searching lower top plate
	double dBtm=U(20000,800);	
	for(int b=0;b<arBmTopPlates.length();b++){
		Beam bm=arBmTopPlates[b];
		if(bm.ptCen().Z()<dBtm){
			bmTop=bm;
			dBtm=bm.ptCen().Z();
		}
	}
	
	if(bmTop.bIsValid()){//Appling nailing to lower top plate
		Body bdBm = bmTop.envelopeBody();
		Point3d ptFrom = bmTop.ptCen();
		Point3d ptTo = bmTop.ptCen();
	
		//Realign to most left and right points of all sheetings
		ptFrom+=vx*vx.dotProduct(ptAllShLeft-ptFrom);
		ptTo+=vx*vx.dotProduct(ptAllShRight-ptTo);
	
		//Check if sheeting is bigger than top plate (UNDO LAST ACTION)
		//Left side
		if(abs(vx.dotProduct(ptFrom-bmTop.ptCen()))>bmTop.solidLength()*.5){
			ptFrom = bdBm.ptCen() - vx * (.5 * bdBm.lengthInDirection(vx));
		}
		//Right side
		if(abs(vx.dotProduct(ptTo-bmTop.ptCen()))>bmTop.solidLength()*.5){
			ptTo = bdBm.ptCen() + vx * (.5 * bdBm.lengthInDirection(vx));				
		}
	
		//Respect minimal ofsset to nailing from sheeting edge
		double dXOffsetOnTopEnds;
		if(dBmEndOff>=dMinOffSheetEdge){
			dXOffsetOnTopEnds=dBmEndOff;
		}
		else{
			dXOffsetOnTopEnds=dMinOffSheetEdge;
		}
		ptFrom+=vx*dXOffsetOnTopEnds;
		ptTo+=-vx*dXOffsetOnTopEnds;
		
		//Realigning offset
		//Respect minimal ofsset to nailing from sheeting edge
		if(dTopOff>=dMinOffSheetEdge){
			ptFrom+= -vy * (.5 * bmTop.dD(vy)-dTopOff);
			ptTo+= -vy * (.5 * bmTop.dD(vy)-dTopOff);		
		}
		else{
			ptFrom+= -vy * (.5 * bmTop.dD(vy)-dMinOffSheetEdge);
			ptTo+= -vy * (.5 * bmTop.dD(vy)-dMinOffSheetEdge);		
		}
		
		if(vy.dotProduct(ptAllShTop-ptFrom)>=dMinOffSheetEdge){//Check if nailing will be placed on top plate
			LineSeg pl(ptFrom,ptTo);
			plAllNailinesToCheck.append(pl);
			arBOnEdge.append(1);
			plAllEdgeNailines.append(pl);
		}
	}
	
	Point3d ptNailingFor16inRule[0];// Will store all big nailing for 16 in. rule
	Point3d ptSupports[0];
	Line ln(_Pt0,vx);
	
	
	Map mapSet;
	mapSet.setInt("Nailed",1);
	double dDistanceBetweenPerpNailing=U(25,1);
	
	////////////////////////////////////////////////////////////////////////////////////////////////////////////// T-Ply only //////////////////////////////////////////////////////////////////////////////////////////////////////////////
	//Checking overlaps if T-Ply
	//Get all overlaps
	Body arBdOverlap[0];
	if(sShMaterial==sTPLY){ //Overlapping stapling
		for( int i=0;i<arShToNail.length();i++ ){
			Sheet sh1 = arShToNail[i];
			Body bdSh1 = sh1.realBody();
			for( int j=0;j<arShToNail.length();j++ ){
				Sheet sh2 = arShToNail[j];
				Body bdSh2 = sh2.realBody();
				if(bdSh1.hasIntersection(bdSh2)&&i!=j){
					Body bdInt=bdSh1;
					bdInt.intersectWith(bdSh2);
					arBdOverlap.append(bdInt);
				}
			}
		}
	
		//Removing duplicated overlaps
		for(int i=0;i<arBdOverlap.length();i++){
			for(int j=0;j<arBdOverlap.length();j++){
				if(arBdOverlap[i].hasIntersection(arBdOverlap[j])&&i!=j){ //Same body
					arBdOverlap.removeAt(j);
					i=0;
				}
			}
		}
		
		//Stapling on overlaps
		for(int i=0;i<arBdOverlap.length();i++){
			Body bdOverlap=arBdOverlap[i];
			bdOverlap.transformBy(-vz*U(10,.1));
			for(int j=0;j<arBmAll.length();j++){
				Beam bm=arBmAll[j];
				Body bdBm=bm.realBody();
				if(bdBm.hasIntersection(bdOverlap)){
					if(bm.type()==_kHeader ){
						Point3d ptBmLeft = bdBm.ptCen() - vx * .5 * bdBm.lengthInDirection(vx);
						Point3d ptBmRight = bdBm.ptCen() + vx * .5 * bdBm.lengthInDirection(vx);
						Point3d ptNew=bdOverlap.ptCen();
						if(vx.dotProduct(ptBmLeft-csEl.ptOrg())<vx.dotProduct(ptNew-csEl.ptOrg())&&vx.dotProduct(ptNew-csEl.ptOrg())<vx.dotProduct(ptBmRight-csEl.ptOrg())){//overlap center is in header
							Point3d ptTop = bdBm.ptCen() + vy * .5 * bdBm.lengthInDirection(vy);
							Point3d ptBottom = bdBm.ptCen() - vy * .5 * bdBm.lengthInDirection(vy);
							//Nailing start & end points (along beam.ptCen() in vy direction)
							Point3d ptFrom = ptTop - vy * 	dBmEdgeOff;
							Point3d ptTo = ptBottom + vy *  ( dBmEdgeOff + dDistanceBetweenPerpNailing) ;		
							ptFrom += vx*vx.dotProduct(ptNew-ptFrom);
							ptTo += vx*vx.dotProduct(ptNew-ptTo);
							if(vy.dotProduct(ptFrom-ptTo)>0){
								//Realigning offset
								//Respect minimal ofsset to nailing from sheeting edge
								LineSeg pl(ptFrom,ptTo);
								ptNailingFor16inRule.append(ptFrom); 
								plAllNailinesToCheck.append(pl);
								arBOnEdge.append(1);
								plAllEdgeNailines.append(pl);
							}
						}
					}
			
					else if(bm.vecX().isParallelTo(vy)){ //Not header and vertical
						Point3d ptTop = bdBm.ptCen() + vy * .5 * bdBm.lengthInDirection(vy);
						Point3d ptBottom = bdBm.ptCen() - vy * .5 * bdBm.lengthInDirection(vy);
				
						//Nailing start & end points (along beam.ptCen() in vy direction)
						Point3d ptFrom = ptTop;
						Point3d ptTo = ptBottom;
				
						//Realign to most top and bottom points of all sheetings
						ptFrom+=vy*vy.dotProduct(ptAllShTop-ptFrom);
						ptTo+=vy*vy.dotProduct(ptAllShBottom-ptTo);
					
						//Check if sheeting is bigger than beam plate (UNDO LAST ACTION)
						//Top side
						if(abs(vy.dotProduct(ptFrom-bm.ptCen()))>bm.solidLength()*.5){
							ptFrom = ptTop;
						}
						//Bottom side
						if(abs(vy.dotProduct(ptTo-bm.ptCen()))>bm.solidLength()*.5){
							ptTo = ptBottom;				
						}
			
						//Respect minimal ofsset to nailing from sheeting edge
						double dYOffsetOnBeamEnds;
						if(dBmEndOff>=dMinOffSheetEdge){
							dYOffsetOnBeamEnds=dBmEndOff;
						}
						else{
							dYOffsetOnBeamEnds=dMinOffSheetEdge;
						}
						ptFrom+=-vy*dYOffsetOnBeamEnds;
						ptTo+=vy*dYOffsetOnBeamEnds;
						
						//Realign to middle of overlap
						ptFrom+=vx*vx.dotProduct(bdOverlap.ptCen()-ptFrom);
						ptTo+=vx*vx.dotProduct(bdOverlap.ptCen()-ptTo);			
						
						LineSeg pl(ptFrom,ptTo);
						plAllNailinesToCheck.append(pl);
						arBOnEdge.append(1);
						plAllEdgeNailines.append(pl);
						ptNailingFor16inRule.append(ptFrom);
						bm.setSubMap("Status",mapSet);	
					}
					ptNailingFor16inRule=ln.orderPoints(ptNailingFor16inRule);			
				}
			}
		}
	}// END if(sShMaterial==sTPLY)	
	////////////////////////////////////////////////////////////////////////////////////////////////////////////// END of T-Ply only ////////////////////////////////////////////////////////////////////////////////////////////////

	//BEAMS NOT ARROUND OPENINGS
	for( int i=0;i<arBmVertical.length();i++ ){
		Beam bm = arBmVertical[i];
		//if(bm.handle()!="C82E5")continue;//reportWarning("\nbNail = " + bNail);
		Body bdBm = bm.realBody();		
		Point3d ptTop = bdBm.ptCen() + vy * .5 * bdBm.lengthInDirection(vy);
		Point3d ptBottom = bdBm.ptCen() - vy * .5 * bdBm.lengthInDirection(vy);
		Point3d ptBmLeft = bdBm.ptCen() - vx * .5 * bdBm.lengthInDirection(vx);
		Point3d ptBmRight = bdBm.ptCen() + vx * .5 * bdBm.lengthInDirection(vx);
		
		//Nailing start & end points (along beam.ptCen() in vy direction)
		Point3d ptFrom = ptTop;
		Point3d ptTo = ptBottom;
		
		//Realign to most top and bottom points of all sheetings
		ptFrom+=vy*vy.dotProduct(ptAllShTop-ptFrom);
		ptTo+=vy*vy.dotProduct(ptAllShBottom-ptTo);
			
		//Check if sheeting is bigger than beam plate (UNDO LAST ACTION)
		//Top side
		if(abs(vy.dotProduct(ptFrom-bm.ptCen()))>bm.solidLength()*.5){
			ptFrom = ptTop;
		}
		//Bottom side
		if(abs(vy.dotProduct(ptTo-bm.ptCen()))>bm.solidLength()*.5){
			ptTo = ptBottom;				
		}
	
		//Respect minimal ofsset to nailing from sheeting edge
		double dYOffsetOnBeamEnds;
		if(dBmEndOff>=dMinOffSheetEdge){
			dYOffsetOnBeamEnds=dBmEndOff;
		}
		else{
			dYOffsetOnBeamEnds=dMinOffSheetEdge;
		}
		ptFrom+=-vy*dYOffsetOnBeamEnds;
		ptTo+=vy*dYOffsetOnBeamEnds;
		
		//Check if a double nailline is needed (sheet split) (in case of OSB) or If beam edge is coincident with sheeting edge
		int bLeftPointFound, bRightPointFound, bCoincidentPointFound;
		Point3d ptLeft, ptRight, ptCoincident;
		int bNail=false;
		for( int j=0;j<arShToNail.length();j++ ){
			Sheet sh = arShToNail[j];
			Body bdSh = sh.realBody();
			Point3d ptShExtreme[]=bdSh.extremeVertices(vx);
			if(ptShExtreme.length()==0)continue;
			Point3d ptShLeft = ptShExtreme[0];
			Point3d ptShRight = ptShExtreme[ptShExtreme.length()-1];
			Body bdBmMoved=bdBm;
			bdBmMoved.transformBy(vz*U(4,.25));
			if(bdSh.hasIntersection(bdBmMoved)){
				bNail=true;
			}
			else continue;
			
			int nSideLast=arFirstLastVerticalHandle.find(bm.handle());//can be -1, 0 or 1

	
			if(sShMaterial==sOSB){ // Normal stapling
				//Double nailing
				if( abs(vx.dotProduct(ptShLeft - ptTop))-dTolerance <= .5 * bm.dD(vx) ){
						bRightPointFound=TRUE;
						ptRight=ptShLeft;
				} 
				if (abs(vx.dotProduct(ptShRight - ptTop))-dTolerance <= .5 * bm.dD(vx) ){
						bLeftPointFound=TRUE;
						ptLeft=ptShRight;
				}
			}// END 	if(sShMaterial==sOSB)		
			
			//Edges coincident
			if( abs(vx.dotProduct(ptShLeft - ptBmLeft )) < dTolerance+U(10, .01) || nSideLast==0){
				bLeftPointFound=TRUE;
				bRightPointFound=FALSE;
				bCoincidentPointFound=TRUE;
				ptCoincident=ptShLeft ;
			} 
			if ((abs(vx.dotProduct(ptShRight - ptBmRight )) < dTolerance+U(10, .01)) || nSideLast==1){
				bLeftPointFound=FALSE;
				bRightPointFound=TRUE;
				bCoincidentPointFound=TRUE;
				ptCoincident=ptShRight ;
			}
			if (bLeftPointFound&&bRightPointFound){
				break;
			}
			if (bCoincidentPointFound){
				break;
			}
				
			
		}//END for( int j=0;j<arShToNail.length();j++ )
	
		if(!bNail){ // Beam is not touching sheeting
			continue;
		}
	
		//Applying nailing where sheeting edge is coincident with beam edge
		//Coincidental in left side
		if(bCoincidentPointFound&&bLeftPointFound&&!bm.subMap("Status").getInt("Nailed")){
			//Realigning offset
			//Respect minimal ofsset to nailing from sheeting edge
			double dOffset=dBmEdgeOff;
			if(dOffset<dMinOffSheetEdge){
				dOffset=dMinOffSheetEdge;
			}
			//ptShRight
			double dMove=.5 * bm.dD(vx)-dOffset;
			double dTestSheet=abs(vx.dotProduct(ptCoincident-ptFrom));
			if(dTestSheet< dMove)dMove=dTestSheet-dOffset;
			ptFrom+=- vx * (.5 * dMove);
			ptTo+=- vx * (.5 * dMove);	
			LineSeg pl(ptFrom,ptTo);
			plAllNailinesToCheck.append(pl);
			arBOnEdge.append(1);
			plAllEdgeNailines.append(pl);
			ptNailingFor16inRule.append(ptFrom);
			bm.setSubMap("Status",mapSet);	
		}
		
		//Coincidental in rigth side
		if(bCoincidentPointFound&&bRightPointFound&&!bm.subMap("Status").getInt("Nailed")){
			//Realigning offset
			//Respect minimal ofsset to nailing from sheeting edge
			double dOffset=dBmEdgeOff;
			if(dOffset<dMinOffSheetEdge){
				dOffset=dMinOffSheetEdge;
			}
			double dMove=.5 * bm.dD(vx)-dOffset;
			double dTestSheet=abs(vx.dotProduct(ptCoincident-ptFrom));
			if(dTestSheet< dMove)dMove=dTestSheet-dOffset;
			ptFrom+=+ vx * (dMove);
			ptTo+=+ vx * (dMove);
			LineSeg pl(ptFrom,ptTo);
			plAllNailinesToCheck.append(pl);
			arBOnEdge.append(1);
			plAllEdgeNailines.append(pl);
			ptNailingFor16inRule.append(ptFrom);
			bm.setSubMap("Status",mapSet);	
		}	
			
		if(sShMaterial==sOSB){ // Normal stapling	
		
			//Applying double nailing
			//Left Nailing
			if(!bCoincidentPointFound&&bLeftPointFound){
				//Realigning offset
				ptFrom = ptTop - vy * 	dBmEndOff;
				ptTo = ptBottom + vy *  dBmEndOff;
				//Respect minimal ofsset to nailing from sheeting edge
				ptFrom+=- vx * (.5 * bm.dD(vx)-dBmEdgeOff);
				ptTo+=- vx * (.5 * bm.dD(vx)-dBmEdgeOff);
				if( (abs(vx.dotProduct(ptFrom - ptLeft ))) - dMinOffSheetEdge < 0 ){
					ptFrom+=vx * (vx.dotProduct(ptBmLeft-ptFrom));
					ptFrom+=vx * (vx.dotProduct(ptLeft-ptBmLeft)-dMinOffSheetEdge);
					ptTo+=vx * (vx.dotProduct(ptBmLeft-ptTo));
					ptTo+=vx * (vx.dotProduct(ptLeft-ptBmLeft)-dMinOffSheetEdge);
				} 
				LineSeg pl(ptFrom,ptTo);
				plAllNailinesToCheck.append(pl);
				arBOnEdge.append(1);
				plAllEdgeNailines.append(pl);	
				ptNailingFor16inRule.append(ptFrom);
				bm.setSubMap("Status",mapSet);	
			}
		
			//Right nailing
			if(!bCoincidentPointFound&&bRightPointFound){
				//Realigning offset
				ptFrom = ptTop - vy * 	dBmEndOff;
				ptTo = ptBottom + vy *  dBmEndOff;		
				//Respect minimal ofsset to nailing from sheeting edge
				ptFrom+= vx * (.5 * bm.dD(vx)-dBmEdgeOff);
				ptTo+= vx * (.5 * bm.dD(vx)-dBmEdgeOff);		
				if( (abs(vx.dotProduct(ptFrom - ptRight ))) - dMinOffSheetEdge < 0 ){
					//ptFrom+=ptBmLeft+vx*5;
					ptFrom+=vx * (vx.dotProduct(ptBmRight-ptFrom));
					ptFrom+=vx * (vx.dotProduct(ptRight-ptBmRight)+dMinOffSheetEdge);
					ptTo+=vx * (vx.dotProduct(ptBmRight-ptTo));
					ptTo+=vx * (vx.dotProduct(ptRight-ptBmRight)+dMinOffSheetEdge);
				}
				LineSeg pl(ptFrom,ptTo);
				plAllNailinesToCheck.append(pl);
				arBOnEdge.append(1);
				plAllEdgeNailines.append(pl);
				ptNailingFor16inRule.append(ptFrom);
				bm.setSubMap("Status",mapSet);	
			}
		}// END 	if(sShMaterial==sOSB)
	
		//LOOKING FOR SINGLE BEAMS
		//Increasing slightly body
		Plane pln(bm.ptCen(),vz);
		int bInModule=false;
		PlaneProfile ppBm=bdBm.getSlice(pln);
		ppBm.shrink(-.08);
		PLine plAllRingsBm[]=ppBm.allRings();
		Body bdBmBigger(plAllRingsBm[0],vz*(bm.dD(vz)+U(10,0.15)),0);
		for(int j=0;j<arBmVertical.length();j++){
			if(bdBmBigger.hasIntersection(arBmVertical[j].realBody()) && i != j){
				bInModule=true;
				break;
			}
		}		 	
		if(!bInModule&&!bm.subMap("Status").getInt("Nailed")){// SINGLE BEAM
			ptFrom = ptTop - vy * 	dBmEndOff;
			ptTo = ptBottom + vy *  dBmEndOff;		
			LineSeg pl(ptFrom,ptTo);
			plAllNailinesToCheck.append(pl);
			arBOnEdge.append(0);
			plAllFieldNailines.append(pl);
			ptNailingFor16inRule.append(ptFrom);
			bm.setSubMap("Status",mapSet);	
		}
		else{
			arBmInModule.append(arBmVertical[i]);	
		}
	}

	//BEAMS ARROUND OPENINGS
	Opening Op[]=el.opening();
	for(int i=0;i<Op.length();i++)//Loop for every opening
	{
		PLine plOp=Op[i].plShape();
		Body bdOp(plOp,el.vecZ()*U(1000,40),0);
		Point3d ptOpVertex[]=plOp.vertexPoints(false);
		Point3d ptExtremeOpVX[]=bdOp.extremeVertices(vx);
		Point3d ptOpLeft=ptExtremeOpVX[0];
		Point3d ptOpRight=ptExtremeOpVX[ptExtremeOpVX.length()-1];
		Point3d ptExtremeOpVY[]=bdOp.extremeVertices(vy);
		Point3d ptOpTop=ptExtremeOpVY[ptExtremeOpVY.length()-1];
		Point3d ptOpBottom=ptExtremeOpVY[0];
	
		CoordSys csOp=Op[i].coordSys();
		Body bdOpShrinked(Op[i].coordSys().ptOrg()+Op[i].coordSys().vecX()*Op[i].width()/2,Op[i].coordSys().vecX(),csEl.vecY(),csEl.vecZ(),Op[i].width()+U(150,U(6)),U(40000,2000),U(1000,36),0,0,0);
		Body bdOpShrinked2(Op[i].coordSys().ptOrg()+Op[i].coordSys().vecX()*Op[i].width()/2,Op[i].coordSys().vecX(),csEl.vecY(),csEl.vecZ(),Op[i].width()+U(300,U(12)),U(40000,2000),U(1000,36),0,0,0);		

		//Right & Left search
		Beam bmAtLeftAndRight[0];
		Beam bmRightCloser, bmLeftCloser;
		for(int j=0;j<arBmAll.length();j++)
		{
			Beam bm=arBmAll[j];
			Body bdBm=bm.envelopeBody();
	
			if(bdOpShrinked2.hasIntersection(bdBm)&&bm.vecX().isParallelTo(vy) && bm.bIsValid()){// Finds all closer beams 
				bmAtLeftAndRight.append(bm);
			}
		}
		
		bmAtLeftAndRight=vx.filterBeamsPerpendicularSort(bmAtLeftAndRight);
		for(int j=0; j<bmAtLeftAndRight.length();j++){// Find closer beam at right
			if(vx.dotProduct(bmAtLeftAndRight[j].ptCen()-ptOpRight) >0){
				bmRightCloser=bmAtLeftAndRight[j];
				break;
			}
		}
		
		bmAtLeftAndRight=(-vx).filterBeamsPerpendicularSort(bmAtLeftAndRight); 
		for(int j=0; j<bmAtLeftAndRight.length();j++){// Find closer beam at right
			if(vx.dotProduct(ptOpLeft-bmAtLeftAndRight[j].ptCen()) >0){
				bmLeftCloser=bmAtLeftAndRight[j];
				break;
			}
		}
		
		//Right nailing on closest beam of opening
		Point3d ptFrom = bmRightCloser.ptCen() + vy * (.5 * bmRightCloser.envelopeBody().lengthInDirection(vy) - dBmEndOff);	
		Point3d ptTo = bmRightCloser.ptCen() - vy * (.5 * bmRightCloser.envelopeBody().lengthInDirection(vy) - dBmEndOff);	
		int bNailingCloser;
		for(int k=0;k<ptNailingFor16inRule.length();k++){
			if(abs(vx.dotProduct(ptNailingFor16inRule[k]-ptFrom))<el.dBeamHeight()*.5){// Nailing will be too close
				bNailingCloser=TRUE;
			}
		}
		if(!bNailingCloser&&!bmRightCloser.subMap("Status").getInt("Nailed") && bmRightCloser.bIsValid()){
			//Realigning offset
			//Respect minimal ofsset to nailing from sheeting edge
			if(dBmEdgeOff>=dMinOffSheetEdge){
				ptFrom+= -vx * (.5 * bmRightCloser.dD(vx)-dBmEdgeOff);
				ptTo+= -vx * (.5 * bmRightCloser.dD(vx)-dBmEdgeOff);		
			}
			else{
				ptFrom+= -vx * (.5 * bmRightCloser.dD(vx)-dMinOffSheetEdge);
				ptTo+= -vx * (.5 * bmRightCloser.dD(vx)-dMinOffSheetEdge);		
			}
			LineSeg pl(ptFrom,ptTo);
			plAllNailinesToCheck.append(pl);
			arBOnEdge.append(1);
			plAllEdgeNailines.append(pl);
			ptNailingFor16inRule.append(ptFrom);
			ptSupports.append(ptFrom);
			bmRightCloser.setSubMap("Status",mapSet);
		}
		
		//Left nailing on closest beam of opening
		ptFrom = bmLeftCloser.ptCen() + vy * (.5 * bmLeftCloser.envelopeBody().lengthInDirection(vy) - dBmEndOff);	
		ptTo = bmLeftCloser.ptCen() - vy * (.5 * bmLeftCloser.envelopeBody().lengthInDirection(vy) - dBmEndOff);	
		bNailingCloser=FALSE;
		for(int k=0;k<ptNailingFor16inRule.length();k++){
			if(abs(vx.dotProduct(ptNailingFor16inRule[k]-ptFrom))<el.dBeamHeight()*.5){// Nailing will be too close
				bNailingCloser=TRUE;
			}
		}
		if(!bNailingCloser&&!bmLeftCloser.subMap("Status").getInt("Nailed") && bmLeftCloser.bIsValid()){
			//Realigning offset
			//Respect minimal ofsset to nailing from sheeting edge
			if(dBmEdgeOff>=dMinOffSheetEdge){
				ptFrom+= +vx * (.5 * bmLeftCloser.dD(vx)-dBmEdgeOff);
				ptTo+= +vx * (.5 * bmLeftCloser.dD(vx)-dBmEdgeOff);		
			}
			else{
				ptFrom+= +vx * (.5 * bmLeftCloser.dD(vx)-dMinOffSheetEdge);
				ptTo+= +vx * (.5 * bmLeftCloser.dD(vx)-dMinOffSheetEdge);		
			}

			LineSeg pl(ptFrom,ptTo);
			plAllNailinesToCheck.append(pl);
			arBOnEdge.append(1);
			plAllEdgeNailines.append(pl);
			ptNailingFor16inRule.append(ptFrom);
			ptSupports.append(ptFrom);
			bmLeftCloser.setSubMap("Status",mapSet);
		}
		
		//Top  & Bottom search
		Beam bmAtTopAndBottom[0];
		Beam bmTopCloser, bmBottomCloser;
		for(int j=0;j<arBmAll.length();j++)
		{	
			Beam bm=arBmAll[j];
			Body bdBm=bm.envelopeBody();
			if(bdOpShrinked.hasIntersection(bdBm)&&bm.vecX().isParallelTo(vx)&&// Finds all closer beams 
			bm.type()!=_kSFBottomPlate &&
			bm.type()!=_kSFTopPlate ){
				bmAtTopAndBottom.append(bm);
			}			
		}	
		
		bmAtTopAndBottom=vy.filterBeamsPerpendicularSort(bmAtTopAndBottom);
		
		//Top Search
		for(int j=0; j<bmAtTopAndBottom.length();j++){// Find closer beam at top
			Beam bm=bmAtTopAndBottom[j];
			if( bm.ptCen().Z() > ptOpTop.Z() ){
				//arBmTopOnOp.append(bm);
				bmTopCloser=bm;
				break;
			}
		}
		//Top nailing
		if(bmTopCloser.bIsValid()&&!bmTopCloser.subMap("Status").getInt("Nailed")){
			Body bdBm=bmTopCloser.realBody();
			Point3d ptBmTop = bdBm.ptCen() + vy * .5 * bdBm.lengthInDirection(vy);
			Point3d ptBmBottom = bdBm.ptCen() - vy * .5 * bdBm.lengthInDirection(vy);
			Point3d ptBmLeft = bdBm.ptCen() - vx * .5 * bdBm.lengthInDirection(vx);
			Point3d ptBmRight = bdBm.ptCen() + vx * .5 * bdBm.lengthInDirection(vx);
			ptFrom = ptBmLeft + vy * ( vy.dotProduct(ptBmBottom-ptBmLeft) ) + vx * dBmEndOff ;
			ptTo = ptBmRight + vy * ( vy.dotProduct(ptBmBottom-ptBmLeft) ) - vx * dBmEndOff;			
	
			//Realigning offset
			//Respect minimal ofsset to nailing from sheeting edge
			if(bmTopCloser.dD(vy)<U(1.5)){
				ptFrom+= +vy * dBmEdgeOffOpeTop2x;
				ptTo+= +vy * dBmEdgeOffOpeTop2x;		
			}
			else if(dBmEdgeOff>=dMinOffSheetEdge){
				ptFrom+= +vy * dBmEdgeOffOpe;
				ptTo+= +vy * dBmEdgeOffOpe;		
			}
			else{
				ptFrom+= +vy * dMinOffSheetEdge;
				ptTo+= +vy * dMinOffSheetEdge;		
			}
			LineSeg pl(ptFrom,ptTo);
			plAllNailinesToCheck.append(pl);
			arBOnEdge.append(1);
			plAllEdgeNailines.append(pl);
			bmTopCloser.setSubMap("Status",mapSet);
		}
	
		//Bottom Search
		for(int j=0; j<bmAtTopAndBottom.length();j++){// Find closer beam at top
			Beam bm=bmAtTopAndBottom[j];
			if( bm.ptCen().Z() < ptOpBottom.Z() ){
				bmBottomCloser=bm;
				}
			else{
				break;
			}
		}
		
		if(bmBottomCloser.bIsValid()&&!bmBottomCloser.subMap("Status").getInt("Nailed")){
			//Bottom nailing
			Body bdBm=bmBottomCloser.realBody();
			Point3d ptBmTop = bdBm.ptCen() + vy * .5 * bdBm.lengthInDirection(vy);
			Point3d ptBmBottom = bdBm.ptCen() - vy * .5 * bdBm.lengthInDirection(vy);
			Point3d ptBmLeft = bdBm.ptCen() - vx * .5 * bdBm.lengthInDirection(vx);
			Point3d ptBmRight = bdBm.ptCen() + vx * .5 * bdBm.lengthInDirection(vx);
			Point3d ptFrom = ptBmLeft + vy * ( vy.dotProduct(ptBmTop-ptBmLeft) ) + vx * dBmEndOff ;
			Point3d ptTo = ptBmRight + vy * ( vy.dotProduct(ptBmTop-ptBmLeft) ) - vx * dBmEndOff;			
	
			//Realigning offset
			//Respect minimal ofsset to nailing from sheeting edge
			if(dBmEdgeOff>=dMinOffSheetEdge){
				ptFrom+= -vy * dBmEdgeOffOpe;
				ptTo+= -vy * dBmEdgeOffOpe;		
			}
			else{
				ptFrom+= -vy * dMinOffSheetEdge;
				ptTo+= -vy * dMinOffSheetEdge;		
			}
			LineSeg pl(ptFrom,ptTo);
			plAllNailinesToCheck.append(pl);
			arBOnEdge.append(1);
			plAllEdgeNailines.append(pl);
			bmBottomCloser.setSubMap("Status",mapSet);
		}
	}
	
	//Line ln(_Pt0,vx); ln already declared
	ptNailingFor16inRule=ln.orderPoints(ptNailingFor16inRule);
	for(int i=0;i<ptNailingFor16inRule.length();i++){
		ptNailingFor16inRule[i]+=vy*vy.dotProduct((_Pt0+vy*dWallHeight)-ptNailingFor16inRule[i]);
	}
	
	//Headers
	//Finding points to nail on header (not counting sheet edges)
	Point3d ptCripples[0];
	for(int i=0;i<arBmCripples.length();i++){
		if(arBmCripples[i].subMap("Status").getInt("Nailed")){
			ptCripples.append(arBmCripples[i].ptCen());
		}
	}

	//Filtering these points if they are closer than the el.beamHeight()
	for(int i=0;i<ptCripples.length();i++){
		for(int j=0;j<ptCripples.length();j++){
			if(abs(vx.dotProduct(ptCripples[i]-ptCripples[j]))<el.dBeamHeight()  && i!=j ){
				ptCripples.removeAt(i);
				i=j=0;
			} 
		}
	}
	ptCripples=ln.orderPoints(ptCripples);

	for(int i=0; i<arBmHeaders.length();i++){
		Point3d ptNailsOnHeader[0];
		Beam bm = arBmHeaders[i];
		if(abs(vz.dotProduct(csEl.ptOrg()-bm.ptCen()))<bm.dD(vz)){// If header "touches" zone 1
			Body bdBm = bm.realBody();		
			Point3d ptBmTop = bdBm.ptCen() + vy * .5 * bdBm.lengthInDirection(vy);
			Point3d ptBmBottom = bdBm.ptCen() - vy * .5 * bdBm.lengthInDirection(vy);
			Point3d ptBmLeft = bdBm.ptCen() - vx * .5 * bdBm.lengthInDirection(vx);
			Point3d ptBmRight = bdBm.ptCen() + vx * .5 * bdBm.lengthInDirection(vx);
			Point3d ptBmCen = bdBm.ptCen();
			double dHeaderLength=bdBm.lengthInDirection(vx);
			bdBm.transformBy(vz*U(25,1));
			
			//Nailing start & end points (along beam.ptCen() in vy direction)
			Point3d ptFrom = ptBmTop - vy * 	dBmEdgeOff;
			Point3d ptTo = ptBmBottom + vy *  ( dBmEdgeOff + dDistanceBetweenPerpNailing) ;		
			if(vy.dotProduct(ptFrom-ptTo)<0){
				ptTo=ptFrom;
				continue;
			}
	
			if(sShMaterial==sOSB){
				//Double nailline (sheet split)
				for( int j=0;j<arShToNail.length();j++ ){// Loop for every sheeting
					Sheet sh = arShToNail[j];
					Body bdSh = sh.realBody();
					if(bdBm.hasIntersection(bdSh)){
						Point3d ptShExtreme[]=bdSh.extremeVertices(vx);
						Point3d ptShLeft = ptShExtreme[0];
						Point3d ptShRight = ptShExtreme[ptShExtreme.length()-1];
						//Double nailing
						//Left nail line of double nailing (rigth edge of sheeting)
						if(abs(vx.dotProduct(ptBmCen-ptShRight))<dHeaderLength*.5+dTolerance){// Right edge of sheeting is on header
							if(abs(vx.dotProduct(ptBmRight-ptShRight))<dTolerance){// Beam and sheeting edges are coincident
								ptFrom+=vx*vx.dotProduct(ptBmRight-ptFrom);
								ptTo+=vx*vx.dotProduct(ptBmRight-ptTo);
								//Realigning offset					
								//Respect minimal ofsset to nailing from sheeting edge
								if(dBmEdgeOff>=dMinOffSheetEdge){
									ptFrom+= -vx * dBmEdgeOff;
									ptTo+= -vx * dBmEdgeOff;		
								}
								else{
									ptFrom+= -vx * dMinOffSheetEdge;
									ptTo+= -vx * dMinOffSheetEdge;		
								}
								LineSeg pl(ptFrom,ptTo);
								plAllNailinesToCheck.append(pl);
								arBOnEdge.append(1);
								plAllEdgeNailines.append(pl);
								ptNailingFor16inRule.append(ptFrom);
								ptNailsOnHeader.append(ptFrom);
							}
							else{// Beam and sheeting edges are not coincident
								ptFrom+=vx*vx.dotProduct(ptShRight-ptFrom);
								ptTo+=vx*vx.dotProduct(ptShRight-ptTo);
								//Realigning offset					
								ptFrom+= -vx * dMinOffSheetEdge;
								ptTo+= -vx * dMinOffSheetEdge;		
								LineSeg pl(ptFrom,ptTo);
								plAllNailinesToCheck.append(pl);
								arBOnEdge.append(1);
								plAllEdgeNailines.append(pl);
								ptNailingFor16inRule.append(ptFrom);
								ptNailsOnHeader.append(ptFrom);
							}
						}
						//Rigth nail line of double nailing (left edge of sheeting)
						if(abs(vx.dotProduct(ptBmCen-ptShLeft))<dHeaderLength*.5+dTolerance){// Left edge of sheeting is on header
							if(abs(vx.dotProduct(ptBmLeft-ptShLeft))<dTolerance){// Beam and sheeting edges are coincident
								ptFrom+=vx*vx.dotProduct(ptBmLeft-ptFrom);
								ptTo+=vx*vx.dotProduct(ptBmLeft-ptTo);
								//Realigning offset					
								//Respect minimal ofsset to nailing from sheeting edge
								if(dBmEdgeOff>=dMinOffSheetEdge){
									ptFrom+= vx * dBmEdgeOff;
									ptTo+= vx * dBmEdgeOff;		
								}
								else{
									ptFrom+= vx * dMinOffSheetEdge;
									ptTo+= vx * dMinOffSheetEdge;		
								}
								LineSeg pl(ptFrom,ptTo);
								plAllNailinesToCheck.append(pl);
								arBOnEdge.append(1);
								plAllEdgeNailines.append(pl);
								ptNailingFor16inRule.append(ptFrom);
								ptNailsOnHeader.append(ptFrom);
							}
							else{// Beam and sheeting edges are not coincident
								ptFrom+=vx*vx.dotProduct(ptShLeft-ptFrom);
								ptTo+=vx*vx.dotProduct(ptShLeft-ptTo);
								//Realigning offset					
								ptFrom+= vx * dMinOffSheetEdge;
								ptTo+= vx * dMinOffSheetEdge;		
								LineSeg pl(ptFrom,ptTo);
								plAllNailinesToCheck.append(pl);
								arBOnEdge.append(1);
								plAllEdgeNailines.append(pl);
								ptNailingFor16inRule.append(ptFrom);
								ptNailsOnHeader.append(ptFrom);
							}
						}								
					}
				}// END (Loop for every sheeting)
			}
	
			//Nailines for cripples and support prolongations
			//Nailines for supports
			ptFrom = ptBmTop - vy * 	dBmEdgeOff;
			ptTo = ptBmBottom + vy *  ( dBmEdgeOff + dDistanceBetweenPerpNailing) ;		
			for(int j=0;j<ptSupports.length();j++){
				Point3d ptNew=ptSupports[j];
				int nNailingCloser;
				if(abs(vx.dotProduct(ptBmCen-ptNew))<dHeaderLength*.5+dTolerance){//ptNew is on header
					for(int k=0;k<ptNailingFor16inRule.length();k++){
						if(abs(vx.dotProduct(ptNailingFor16inRule[k]-ptNew))<=el.dBeamHeight()*.5&&abs(vx.dotProduct(ptNailingFor16inRule[k]-ptNew))>dTolerance){// There is a nailing closer
							nNailingCloser=TRUE;
						}
					}
					if(!nNailingCloser){
						ptFrom+=vx*vx.dotProduct(ptNew-ptFrom);
						ptTo+=vx*vx.dotProduct(ptNew-ptTo);
						LineSeg pl(ptFrom,ptTo);
						plAllNailinesToCheck.append(pl);
						plAllFieldNailines.append(pl);
						arBOnEdge.append(0);
						ptNailingFor16inRule.append(ptFrom);
						ptNailsOnHeader.append(ptFrom);
						ptNailingFor16inRule=ln.orderPoints(ptNailingFor16inRule);
					}
				}
			}

			//Searching points in the header
			//Nailines for cripples prolongations 
			ptFrom = ptBmTop - vy * 	dBmEdgeOff;
			ptTo = ptBmBottom + vy *  ( dBmEdgeOff + dDistanceBetweenPerpNailing) ;		
			for(int j=0;j<ptCripples.length();j++){
				Point3d ptNew=ptCripples[j];
				int nNailingCloser, bNailingUnder;
				if(abs(vx.dotProduct(ptBmCen-ptNew))<dHeaderLength*.5+dTolerance){//ptNew is on header
					for(int k=0;k<ptNailingFor16inRule.length();k++){
						if(abs(vx.dotProduct(ptNailingFor16inRule[k]-ptNew))<=el.dBeamHeight()&&abs(vx.dotProduct(ptNailingFor16inRule[k]-ptNew))>dTolerance){// There is a nailing closer
							nNailingCloser=TRUE;
						}
					}
					if(!nNailingCloser){
						ptFrom+=vx*vx.dotProduct(ptNew-ptFrom);
						ptTo+=vx*vx.dotProduct(ptNew-ptTo);
						LineSeg pl(ptFrom,ptTo);
						plAllNailinesToCheck.append(pl);
						arBOnEdge.append(0);
						plAllFieldNailines.append(pl);
						ptNailingFor16inRule.append(ptFrom);
						ptNailsOnHeader.append(ptFrom);
						ptNailingFor16inRule=ln.orderPoints(ptNailingFor16inRule);
					}
				}
			}		
		}// END (If header "touches" zone 1)
	}
	
	// Appling nailing to modules that don't have
	arBmInModule=vx.filterBeamsPerpendicularSort(arBmInModule);
	Plane plnOrg(csEl.ptOrg(),vz);
	for(int i=0;i<arBmInModule.length()-1;i++){
		Beam arBmActualModule[0];
		Beam bmFirst=arBmInModule[i];
		arBmActualModule.append(bmFirst);
		int nLast;
		
		//Identifying every module (In openings won't be the whole module)
		for(int j=i;j<arBmInModule.length()-1;j++){
			bmFirst=arBmInModule[j];
			Body bdBmFirst=bmFirst.envelopeBody();
			PlaneProfile ppFirst=bdBmFirst.extractContactFaceInPlane(plnOrg,U(5,0.4));
			ppFirst.shrink(-U(3,.02));
			PLine plAllOp[]=ppFirst.allRings();
			PLine plShrinked=plAllOp[0];
			Body bdShrinked (plShrinked,vz*U(50,3),0);
			Beam bmNext=	arBmInModule[j+1];
			Body bdNext=bmNext.envelopeBody();
			if(bdShrinked.hasIntersection(bdNext)){
				arBmActualModule.append(bmNext);		
			}
			else{
				i=j;
				break
			}
		}
	
		//Checking if Module has any component nailed
		int bNail=TRUE;
		for(int j=0;j<arBmActualModule.length();j++){
			Beam bm=arBmActualModule[j];
			if(bm.subMap("Status").getInt("Nailed")){
				bNail=false;		
			}
		}
		
		int nBeams=arBmActualModule.length();
		if(bNail&&nBeams>1){		
			Beam bmToNail;
			int nIndex;
			if(nBeams%2==0){// Even number
				nIndex=(nBeams/2)-1;
				bmToNail=arBmActualModule[nIndex];
			}
			else{// Odd number
				nIndex=(nBeams/2);
				bmToNail=arBmActualModule[nIndex];
			}
			
			//Apply nailing
			if(bmToNail.bIsValid()){
			
				Body bdBm=bmToNail.envelopeBody();
				Point3d ptTop = bdBm.ptCen() + vy * .5 * bdBm.lengthInDirection(vy);
				Point3d ptBottom = bdBm.ptCen() - vy * .5 * bdBm.lengthInDirection(vy);
				Point3d ptFrom=ptTop-vy*dBmEndOff;
				Point3d ptTo=ptBottom+vy*dBmEndOff;
			
				if(!bmToNail.subMap("Status").getInt("Nailed")){
					//Realigning offset
					//Respect minimal ofsset to nailing from sheeting edge
					LineSeg pl(ptFrom,ptTo);
					plAllNailinesToCheck.append(pl);
					arBOnEdge.append(0);
					plAllFieldNailines.append(pl);
					ptNailingFor16inRule.append(ptFrom);
					bmToNail.setSubMap("Status",mapSet);	
				}
			}
		}
	}

	//Applying 16" rule
	//From left to right
	//On full size beams
	//Line ln(_Pt0,vx); ln already declared
	ptNailingFor16inRule=ln.orderPoints(ptNailingFor16inRule);
	for(int i=0; i<ptNailingFor16inRule.length()-1;i++){
		Point3d pt1=ptNailingFor16inRule[i];
		Point3d pt2=ptNailingFor16inRule[i+1];
		if(vx.dotProduct(pt2-pt1)>dHorizontalSpacing+dTolerance){ // not acomplishing 16" rule
			//Nailing on vertical beams
			Beam  arBmToNail[0];
			for(int j=0;j<arBmVertical.length();j++){
				Beam bm=arBmVertical[j];
				Body bdBm=bm.envelopeBody();
				Point3d ptExtremeBm[]=bdBm.extremeVertices(vx);
				Point3d ptBmLeft=ptExtremeBm[0];
				Point3d ptBmRight=ptExtremeBm[ptExtremeBm.length()-1];
				if(vx.dotProduct(pt1-csEl.ptOrg())<vx.dotProduct(bm.ptCen()-csEl.ptOrg())&&vx.dotProduct(bm.ptCen()-csEl.ptOrg())<vx.dotProduct(pt2-csEl.ptOrg())//Beam is between pt1 and pt2
				&& bm.envelopeBody().lengthInDirection(vy)>=dWallHeight *.95 //Beam is full size
				&& !bm.subMap("Status").getInt("Nailed")){ //Beam has not nailing
					arBmToNail.append(bm);
				}
			}
			if(arBmToNail.length()>0){
				Beam bmToNail;
				//Place nailing in most middle stud available
				int nBeams=arBmToNail.length();
				int nIndex;
				if(nBeams%2==0){// Even number
					nIndex=(nBeams/2)-1;
					bmToNail=arBmToNail[nIndex];
				}
				else{// Odd number
					nIndex=(nBeams/2);
					bmToNail=arBmToNail[nIndex];
				}
				if(bmToNail.bIsValid()){
					Body bdBm=bmToNail.envelopeBody();
					Point3d ptTop = bdBm.ptCen() + vy * .5 * bdBm.lengthInDirection(vy);
					Point3d ptBottom = bdBm.ptCen() - vy * .5 * bdBm.lengthInDirection(vy);
					Point3d ptFrom=ptTop-vy*dBmEndOff;
					Point3d ptTo=ptBottom+vy*dBmEndOff;
		
					if(!bmToNail.subMap("Status").getInt("Nailed")){
						//Realigning offset
						//Respect minimal ofsset to nailing from sheeting edge
						LineSeg pl(ptFrom,ptTo);
						plAllNailinesToCheck.append(pl);
						arBOnEdge.append(0);
						plAllFieldNailines.append(pl);
						ptNailingFor16inRule.append(ptFrom);
						ptNailingFor16inRule=ln.orderPoints(ptNailingFor16inRule);				
						bmToNail.setSubMap("Status",mapSet);
						i=0;
					}						
				}
			}
		}
	}

	//Applying 16" rule
	//From left to right
	//On jacks
	//Line ln(_Pt0,vx); ln already declared
	ptNailingFor16inRule=ln.orderPoints(ptNailingFor16inRule);
	for(int i=0; i<ptNailingFor16inRule.length()-1;i++){
		Point3d pt1=ptNailingFor16inRule[i];
		Point3d pt2=ptNailingFor16inRule[i+1];
		if(vx.dotProduct(pt2-pt1)>dHorizontalSpacing+dTolerance){ // not acomplishing 16" rule
			//Nailing on vertical beams
			Beam arBmJackUnderOp[0],arBmJackOverOp[0];
			for(int j=0;j<arBmVertical.length();j++){
				Beam bm=arBmVertical[j];
				Body bdBm=bm.envelopeBody();
				Point3d ptExtremeBm[]=bdBm.extremeVertices(vx);
				Point3d ptBmLeft=ptExtremeBm[0];
				Point3d ptBmRight=ptExtremeBm[ptExtremeBm.length()-1];
				if(vx.dotProduct(pt1-csEl.ptOrg())<vx.dotProduct(bm.ptCen()-csEl.ptOrg())&&vx.dotProduct(bm.ptCen()-csEl.ptOrg())<vx.dotProduct(pt2-csEl.ptOrg())//Beam is between pt1 and pt2
				&& !bm.subMap("Status").getInt("Nailed")){ //Beam has not nailing
					if(bm.type()==_kSFJackOverOpening){
						arBmJackOverOp.append(bm);
					}
					if(bm.type()==_kSFJackUnderOpening){
						arBmJackUnderOp.append(bm);
					}				
				}
			}
			
			//Jack over opening
			if(arBmJackOverOp.length()>0){// There are jacks over openings
				Beam bmJackOverOpToNail;
				//Place nailing in most middle stud available
				int nBeams=arBmJackOverOp.length();
				int nIndex;
				if(nBeams%2==0){// Even number
					nIndex=(nBeams/2)-1;
					bmJackOverOpToNail=arBmJackOverOp[nIndex];
				}
				else{// Odd number
					nIndex=(nBeams/2);
					bmJackOverOpToNail=arBmJackOverOp[nIndex];
				}
				if(bmJackOverOpToNail.bIsValid()){
					Body bdBm=bmJackOverOpToNail.envelopeBody();
					Point3d ptTop = bdBm.ptCen() + vy * .5 * bdBm.lengthInDirection(vy);
					Point3d ptBottom = bdBm.ptCen() - vy * .5 * bdBm.lengthInDirection(vy);
					Point3d ptFrom=ptTop-vy*dBmEndOff;
					Point3d ptTo=ptBottom+vy*dBmEndOff;
					if(!bmJackOverOpToNail.subMap("Status").getInt("Nailed")){
						//Realigning offset
						//Respect minimal ofsset to nailing from sheeting edge
						LineSeg pl(ptFrom,ptTo);
						plAllNailinesToCheck.append(pl);
						arBOnEdge.append(0);
						plAllFieldNailines.append(pl);
						ptNailingFor16inRule.append(ptFrom);
						ptNailingFor16inRule=ln.orderPoints(ptNailingFor16inRule);				
						bmJackOverOpToNail.setSubMap("Status",mapSet);
						i=0;
					}
					
					//Jack under opening (ONLY IF THERE IS A JACK OVER OPENING PRESENT AND ALIGNED)
					Point3d ptNew=bmJackOverOpToNail.ptCen();
					//Searching jack under opening aligned
					Beam bmJackUnderOpToNail;
					for(int k=0;k<arBmJackUnderOp.length();k++){
						Body bdBm2=arBmJackUnderOp[k].envelopeBody();
						Point3d ptBmLeft = bdBm2.ptCen() - vx * .5 * bdBm2.lengthInDirection(vx);
						Point3d ptBmRight = bdBm2.ptCen() + vx * .5 * bdBm2.lengthInDirection(vx);
						if(vx.dotProduct(ptBmLeft-csEl.ptOrg())<vx.dotProduct(ptNew-csEl.ptOrg())&&vx.dotProduct(ptNew-csEl.ptOrg())<vx.dotProduct(ptBmRight-csEl.ptOrg())){//ptNew is between left and right point of jack
							bmJackUnderOpToNail=arBmJackUnderOp[k];
						}
					}
					if(bmJackUnderOpToNail.bIsValid()){
						Body bdBm2=bmJackUnderOpToNail.envelopeBody();
						Point3d ptTop = bdBm2.ptCen() + vy * .5 * bdBm2.lengthInDirection(vy);
						Point3d ptBottom = bdBm2.ptCen() - vy * .5 * bdBm2.lengthInDirection(vy);
						Point3d ptFrom=ptTop-vy*dBmEndOff;
						Point3d ptTo=ptBottom+vy*dBmEndOff;
						if(!bmJackUnderOpToNail.subMap("Status").getInt("Nailed")){
							//Realigning offset
							//Respect minimal ofsset to nailing from sheeting edge
							LineSeg pl(ptFrom,ptTo);
							plAllNailinesToCheck.append(pl);
							arBOnEdge.append(0);
							plAllFieldNailines.append(pl);
							bmJackUnderOpToNail.setSubMap("Status",mapSet);
						}
					}
					
					//Header (ONLY IF THERE IS A JACK OVER OPENING PRESENT AND ALIGNED)
					Beam bmHeaderOverJack;
					for(int k=0;k<arBmHeaders.length();k++){
						Body bdBm2=arBmHeaders[k].envelopeBody();
						Point3d ptBmLeft = bdBm2.ptCen() - vx * .5 * bdBm2.lengthInDirection(vx);
						Point3d ptBmRight = bdBm2.ptCen() + vx * .5 * bdBm2.lengthInDirection(vx);
						if(vx.dotProduct(ptBmLeft-csEl.ptOrg())<vx.dotProduct(ptNew-csEl.ptOrg())&&vx.dotProduct(ptNew-csEl.ptOrg())<vx.dotProduct(ptBmRight-csEl.ptOrg())//ptNew is between left and right point of jack
						&&	abs(vz.dotProduct(csEl.ptOrg()-bdBm2.ptCen()))<arBmHeaders[k].dD(vz)){// If header "touches" zone 1
							bmHeaderOverJack=arBmHeaders[k];
						}
					}
					if(bmHeaderOverJack.bIsValid()){
						Body bdBm2=bmHeaderOverJack.envelopeBody();
						Point3d ptTop = bdBm2.ptCen() + vy * .5 * bdBm2.lengthInDirection(vy);
						Point3d ptBottom = bdBm2.ptCen() - vy * .5 * bdBm2.lengthInDirection(vy);
						//Nailing start & end points (along beam.ptCen() in vy direction)
						Point3d ptFrom = ptTop - vy * 	dBmEdgeOff;
						Point3d ptTo = ptBottom + vy *  ( dBmEdgeOff + dDistanceBetweenPerpNailing) ;		
						ptFrom += vx*vx.dotProduct(ptNew-ptFrom );
						ptTo += vx*vx.dotProduct(ptNew-ptTo );	
						if(vy.dotProduct(ptFrom-ptTo)>0){
							//Realigning offset
							//Respect minimal ofsset to nailing from sheeting edge
							LineSeg pl(ptFrom,ptTo);
							plAllNailinesToCheck.append(pl);
							arBOnEdge.append(0);
							plAllFieldNailines.append(pl);
						}
					}				
					ptNailingFor16inRule=ln.orderPoints(ptNailingFor16inRule);				
				}// END if(bmJackOverOpToNail.bIsValid())
			}// END if(arBmJackOverOp.length()>0){// There are jacks over openings
	
			else if(arBmJackOverOp.length()==0 && arBmJackUnderOp.length()>0){// There is not jacks over openings and THERE ARE jacks under openings
				Beam bmJackUnderOpToNail;
				//Place nailing in most middle stud available
				int nBeams=arBmJackUnderOp.length();
				int nIndex;
				if(nBeams%2==0){// Even number
					nIndex=(nBeams/2)-1;
					bmJackUnderOpToNail=arBmJackUnderOp[nIndex];
				}
				else{// Odd number
					nIndex=(nBeams/2);
					bmJackUnderOpToNail=arBmJackUnderOp[nIndex];
				}
				if(bmJackUnderOpToNail.bIsValid()){
					Body bdBm=bmJackUnderOpToNail.envelopeBody();
					Point3d ptTop = bdBm.ptCen() + vy * .5 * bdBm.lengthInDirection(vy);
					Point3d ptBottom = bdBm.ptCen() - vy * .5 * bdBm.lengthInDirection(vy);
					Point3d ptFrom=ptTop-vy*dBmEndOff;
					Point3d ptTo=ptBottom+vy*dBmEndOff;
					if(!bmJackUnderOpToNail.subMap("Status").getInt("Nailed")){
						//Realigning offset
						//Respect minimal ofsset to nailing from sheeting edge
						LineSeg pl(ptFrom,ptTo);
						plAllNailinesToCheck.append(pl);
						arBOnEdge.append(0);
						plAllFieldNailines.append(pl);
						ptNailingFor16inRule.append(ptFrom);
						ptNailingFor16inRule=ln.orderPoints(ptNailingFor16inRule);				
						bmJackUnderOpToNail.setSubMap("Status",mapSet);
						i=0;
						//Header (ONLY IF THERE IS A JACK OVER OPENING PRESENT AND ALIGNED)
						Point3d ptNew=bmJackUnderOpToNail.ptCen();
						Beam bmHeaderOverJack;
						for(int k=0;k<arBmHeaders.length();k++){
							Body bdBm2=arBmHeaders[k].envelopeBody();
							Point3d ptBmLeft = bdBm2.ptCen() - vx * .5 * bdBm2.lengthInDirection(vx);
							Point3d ptBmRight = bdBm2.ptCen() + vx * .5 * bdBm2.lengthInDirection(vx);
							if(vx.dotProduct(ptBmLeft-csEl.ptOrg())<vx.dotProduct(ptNew-csEl.ptOrg())&&vx.dotProduct(ptNew-csEl.ptOrg())<vx.dotProduct(ptBmRight-csEl.ptOrg())//ptNew is between left and right point of jack
							&&	abs(vz.dotProduct(csEl.ptOrg()-bdBm2.ptCen()))<arBmHeaders[k].dD(vz)){// If header "touches" zone 1
								bmHeaderOverJack=arBmHeaders[k];
							}
						}
						if(bmHeaderOverJack.bIsValid()){
							Body bdBm2=bmHeaderOverJack.envelopeBody();
							Point3d ptTop = bdBm2.ptCen() + vy * .5 * bdBm2.lengthInDirection(vy);
							Point3d ptBottom = bdBm2.ptCen() - vy * .5 * bdBm2.lengthInDirection(vy);
							//Nailing start & end points (along beam.ptCen() in vy direction)
							Point3d ptFrom = ptTop - vy * 	dBmEdgeOff;
							Point3d ptTo = ptBottom + vy *  ( dBmEdgeOff + dDistanceBetweenPerpNailing) ;		
							ptFrom += vx*vx.dotProduct(ptNew-ptFrom );
							ptTo += vx*vx.dotProduct(ptNew-ptTo );	
							if(vy.dotProduct(ptFrom-ptTo)>0){
								//Realigning offset
								//Respect minimal ofsset to nailing from sheeting edge
								LineSeg pl(ptFrom,ptTo);
								plAllNailinesToCheck.append(pl);
								arBOnEdge.append(0);
								plAllFieldNailines.append(pl);
							}
						}				
						ptNailingFor16inRule=ln.orderPoints(ptNailingFor16inRule);				
					}//END if(!bmJackUnderOpToNail.subMap("Status").getInt("Nailed")){
				}// END if(bmJackUnderOpToNail.bIsValid()){
			}// END else if(arBmJackOverOp.length()==0 && arBmJackUnderOp.length()>0){// There is not jacks over openings and THERE ARE jacks under openings
		}// END if(vx.dotProduct(pt2-pt1)>dHorizontalSpacing+dTolerance){ // not acomplishing 16" rule
	}//  END for(int i=0; i<ptNailingFor16inRule.length()-1;i++)

	//Applying 16" rule
	//From left to right
	//On headers only
	//Line ln(_Pt0,vx); ln already declared
	ptNailingFor16inRule=ln.orderPoints(ptNailingFor16inRule);
	for(int i=0; i<ptNailingFor16inRule.length()-1;i++){
		Point3d pt1=ptNailingFor16inRule[i];
		Point3d pt2=ptNailingFor16inRule[i+1];
		Beam bmHeaderToNail;
		if(vx.dotProduct(pt2-pt1)>dHorizontalSpacing+dTolerance){ // not acomplishing 16" rule
			for(int k=0;k<arBmHeaders.length();k++){
				Body bdBm2=arBmHeaders[k].envelopeBody();
				Point3d ptBmLeft = bdBm2.ptCen() - vx * .5 * bdBm2.lengthInDirection(vx);
				Point3d ptBmRight = bdBm2.ptCen() + vx * .5 * bdBm2.lengthInDirection(vx);
				if(vx.dotProduct(ptBmLeft-csEl.ptOrg())<vx.dotProduct(pt1-csEl.ptOrg())&&vx.dotProduct(pt2-csEl.ptOrg())<vx.dotProduct(ptBmRight-csEl.ptOrg())//pt1 and pt2 are in header
				&&	abs(vz.dotProduct(csEl.ptOrg()-bdBm2.ptCen()))<arBmHeaders[k].dD(vz)){// If header "touches" zone 1
						bmHeaderToNail=arBmHeaders[k];
				}
			}
		}
		if(bmHeaderToNail.bIsValid()){
			Point3d ptNew=pt1+vx*dHorizontalSpacing;
			Body bdBm2=bmHeaderToNail.envelopeBody();
			Point3d ptTop = bdBm2.ptCen() + vy * .5 * bdBm2.lengthInDirection(vy);
			Point3d ptBottom = bdBm2.ptCen() - vy * .5 * bdBm2.lengthInDirection(vy);
			//Nailing start & end points (along beam.ptCen() in vy direction)
			Point3d ptFrom = ptTop - vy * 	dBmEdgeOff;
			Point3d ptTo = ptBottom + vy *  ( dBmEdgeOff + dDistanceBetweenPerpNailing) ;		
			ptFrom += vx*vx.dotProduct(ptNew-ptFrom);
			ptTo += vx*vx.dotProduct(ptNew-ptTo);
			if(vy.dotProduct(ptFrom-ptTo)>0){
				//Realigning offset
				//Respect minimal ofsset to nailing from sheeting edge
				LineSeg pl(ptFrom,ptTo);
				ptNailingFor16inRule.append(ptFrom);
				plAllNailinesToCheck.append(pl);
				arBOnEdge.append(0);
				plAllFieldNailines.append(pl);
				i=0;
			}
		}				
		ptNailingFor16inRule=ln.orderPoints(ptNailingFor16inRule);	
	}
	
	//Final check of 16" rule
	ptNailingFor16inRule=ln.orderPoints(ptNailingFor16inRule);
	for(int i=0; i<ptNailingFor16inRule.length()-1;i++){
		Point3d pt1=ptNailingFor16inRule[i];
		Point3d pt2=ptNailingFor16inRule[i+1];
		if(vx.dotProduct(pt2-pt1)>dHorizontalSpacing+dTolerance){ // not acomplishing 16" rule
			//reportMessage("\nWARNING: Element "+el.number()+" does not accomplish the 16 in. rule. To see the problem, turn ON the debug mode of the tsl.\n");
			PLine pl1;
			Point3d ptTop=csEl.ptOrg()+vy*(dWallHeight+U(250,10));
			pl1.addVertex(pt1);
			pl1.addVertex(pt1+vy*vy.dotProduct(ptTop-pt1));
			pl1.addVertex(pt2+vy*vy.dotProduct(ptTop-pt2));
			pl1.addVertex(pt2);
			pl1.vis(1);	
		}
	}
	
	//Project the LineSegments on working plane
	Plane pln(csEl.ptOrg(),vz);
	plAllNailinesToCheck = pln.projectLineSegs(plAllNailinesToCheck);

	//Checking if nailines will have interference
	int bInterference = FALSE;
	int arIndexToRemove[0];
	double dRadiusCapsule=U(2,.03);
	
	for(int i=0;i<plAllNailinesToCheck.length()-1;i++){
		for(int j=i+1;j<plAllNailinesToCheck.length();j++){
			if (plAllNailinesToCheck[i].distanceTo(plAllNailinesToCheck[j])<=dRadiusCapsule) {
				LineSeg pl=plAllNailinesToCheck[i];
				LineSeg pl2=plAllNailinesToCheck[j];
				if (pl.length()>pl2.length())
					arIndexToRemove.append(j);
				else 
					arIndexToRemove.append(i);
				// bInterference = TRUE;
			}
		}
	}
	
	///sort from biggests to smallest
	//Sort these items by the location
	for ( int i = arIndexToRemove.length() -1; i >=0  ; i-- ) {		
		int iMax = i ;			
		for ( int j = 0; j	<= i  ; j++ ) {
			if ( arIndexToRemove[ iMax ] < arIndexToRemove[j]) {
				iMax = j ;
			}
		}		
		arIndexToRemove.swap(iMax, i );
	}// end>Sorting
	
	//remove double lines
	for(int i=arIndexToRemove.length()-1;i>-1;i--)
	{
		plAllNailinesToCheck.removeAt(arIndexToRemove[i]);
		arBOnEdge.removeAt(arIndexToRemove[i]);
	}
			
	if(bInterference){
		String sErrorMsg="\nWARNING: Element "+el.number()+" has interfiering nailines";
		reportMessage(sErrorMsg);
		Wall wl=(Wall)el;
		PLine pl(wl.ptStart(),wl.ptEnd());
		Display dp(0);
		dp.textHeight(U(5));
		dp.draw(sErrorMsg,pl.ptMid(),vx,vy,0,1);
		return;
	}
	else{// Placing nailing
		//Edge nailings
		for(int i=0;i<plAllNailinesToCheck.length();i++){
			double dSpacing=dFieldSpacing;
			if(arBOnEdge[i])dSpacing=dEdgeSpacing;
			LineSeg pl=plAllNailinesToCheck[i];
			Point3d pt1=pl.ptStart();
			Point3d pt2=pl.ptEnd();	
			ElemNail elemNailRight(nZoneIndex, pt1 , pt2 , dSpacing, nToolingIndex);
			el.addTool(elemNailRight);	
		}
		/*
		for(int i=0;i<plAllEdgeNailines.length();i++){
			LineSeg pl=plAllEdgeNailines[i];
			Point3d pt1=pl.ptStart();
			Point3d pt2=pl.ptEnd();	
			ElemNail elemNailRight(nZoneIndex, pt1 , pt2 , dEdgeSpacing, nToolingIndex);
			//el.addTool(elemNailRight);	
		}	
		//Field nailings
		for(int i=0;i<plAllFieldNailines.length();i++){
			LineSeg pl=plAllFieldNailines[i];
			Point3d pt1=pl.ptStart();
			Point3d pt2=pl.ptEnd();	
			ElemNail elemNailRight(nZoneIndex, pt1 , pt2 , dFieldSpacing, nToolingIndex);
			//el.addTool(elemNailRight);	
		//}
		*/
			
	}



#End
#BeginThumbnail
M_]C_X``02D9)1@`!`@$`>`!X``#_X11\17AI9@``34T`*@````@`!P$2``,`
M```!``$```$:``4````!````8@$;``4````!````:@$H``,````!``(```$Q
M``(````4````<@$R``(````4````AH=I``0````!````G````,@```!X````
M`0```'@````!061O8F4@4&AO=&]S:&]P(#<N,``R,#`W.C`U.C,P(#$W.C`S
M.C(S``````.@`0`#`````?__``"@`@`$`````0```:"@`P`$`````0```64`
M````````!@$#``,````!``8```$:``4````!```!%@$;``4````!```!'@$H
M``,````!``(```(!``0````!```!)@("``0````!```33@````````!(````
M`0```$@````!_]C_X``02D9)1@`!`@$`2`!(``#_[0`,061O8F5?0TT``O_N
M``Y!9&]B90!D@`````'_VP"$``P("`@)"`P)"0P1"PH+$14/#`P/%1@3$Q43
M$Q@1#`P,#`P,$0P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P!#0L+#0X-
M$`X.$!0.#@X4%`X.#@X4$0P,#`P,$1$,#`P,#`P1#`P,#`P,#`P,#`P,#`P,
M#`P,#`P,#`P,#`P,#/_``!$(`&X`@`,!(@`"$0$#$0'_W0`$``C_Q`$_```!
M!0$!`0$!`0`````````#``$"!`4&!P@)"@L!``$%`0$!`0$!``````````$`
M`@,$!08'"`D*"Q```00!`P($`@4'!@@%`PPS`0`"$0,$(1(Q!4%181,B<8$R
M!A21H;%"(R054L%B,S1R@M%#!R624_#A\6-S-1:BLH,F1)-49$7"HW0V%])5
MXF7RLX3#TW7C\T8GE*2%M)7$U.3TI;7%U>7U5F9VAI:FML;6YO8W1U=G=X>7
MI[?'U^?W$0`"`@$"!`0#!`4&!P<&!34!``(1`R$Q$@1!46%Q(A,%,H&1%*&Q
M0B/!4M'P,R1BX7*"DD-3%6-S-/$E!A:BLH,')C7"TD235*,79$55-G1EXO*S
MA,/3=>/S1I2DA;25Q-3D]*6UQ=7E]59F=H:6IK;&UN;V)S='5V=WAY>GM\?_
MV@`,`P$``A$#$0`_``Y/\U_;K_\`/C%8]+W.8?4+V1O;51==LW#>QMSL>M[*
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
M24T#\P``````"0```````````0`X0DE-!`H```````$``#A"24TG$```````
M"@`!``````````$X0DE-`_4``````$@`+V9F``$`;&9F``8```````$`+V9F
M``$`H9F:``8```````$`,@````$`6@````8```````$`-0````$`+0````8`
M``````$X0DE-`_@``````'```/____________________________\#Z```
M``#_____________________________`^@`````____________________
M_________P/H`````/____________________________\#Z```.$))300`
M```````"``(X0DE-!`(```````8````````X0DE-!`@``````!`````!```"
M0````D``````.$))300>```````$`````#A"24T$&@`````#40````8`````
M`````````64```&@````#@!3`&@`90!E`'0`4P!P`&P`:0!T`'0`:0!N`&<`
M```!``````````````````````````$``````````````:````%E````````
M``````````````$`````````````````````````$`````$```````!N=6QL
M`````@````9B;W5N9'-/8FIC`````0```````%)C=#$````$`````%1O<"!L
M;VYG``````````!,969T;&]N9P``````````0G1O;6QO;F<```%E`````%)G
M:'1L;VYG```!H`````9S;&EC97-6;$QS`````4]B:F,````!```````%<VQI
M8V4````2````!W-L:6-E241L;VYG``````````=G<F]U<$E$;&]N9P``````
M```&;W)I9VEN96YU;0````Q%4VQI8V5/<FEG:6X````-875T;T=E;F5R871E
M9`````!4>7!E96YU;0````I%4VQI8V54>7!E`````$EM9R`````&8F]U;F1S
M3V)J8P````$```````!28W0Q````!`````!4;W`@;&]N9P``````````3&5F
M=&QO;F<``````````$)T;VUL;VYG```!90````!29VAT;&]N9P```:`````#
M=7)L5$585`````$```````!N=6QL5$585`````$```````!-<V=E5$585```
M``$```````9A;'1486=415A4`````0``````#F-E;&Q497AT27-(5$U,8F]O
M;`$````(8V5L;%1E>'1415A4`````0``````"6AO<GI!;&EG;F5N=6T````/
M15-L:6-E2&]R>D%L:6=N````!V1E9F%U;'0````)=F5R=$%L:6=N96YU;0``
M``]%4VQI8V5697)T06QI9VX````'9&5F875L=`````MB9T-O;&]R5'EP965N
M=6T````115-L:6-E0D=#;VQO<E1Y<&4`````3F]N90````ET;W!/=71S971L
M;VYG``````````IL969T3W5T<V5T;&]N9P`````````,8F]T=&]M3W5T<V5T
M;&]N9P`````````+<FEG:'1/=71S971L;VYG```````X0DE-!!$```````$!
M`#A"24T$%```````!`````0X0DE-!`P`````$VH````!````@````&X```&`
M``"E````$TX`&``!_]C_X``02D9)1@`!`@$`2`!(``#_[0`,061O8F5?0TT`
M`O_N``Y!9&]B90!D@`````'_VP"$``P("`@)"`P)"0P1"PH+$14/#`P/%1@3
M$Q43$Q@1#`P,#`P,$0P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P!#0L+
M#0X-$`X.$!0.#@X4%`X.#@X4$0P,#`P,$1$,#`P,#`P1#`P,#`P,#`P,#`P,
M#`P,#`P,#`P,#`P,#`P,#/_``!$(`&X`@`,!(@`"$0$#$0'_W0`$``C_Q`$_
M```!!0$!`0$!`0`````````#``$"!`4&!P@)"@L!``$%`0$!`0$!````````
M``$``@,$!08'"`D*"Q```00!`P($`@4'!@@%`PPS`0`"$0,$(1(Q!4%181,B
M<8$R!A21H;%"(R054L%B,S1R@M%#!R624_#A\6-S-1:BLH,F1)-49$7"HW0V
M%])5XF7RLX3#TW7C\T8GE*2%M)7$U.3TI;7%U>7U5F9VAI:FML;6YO8W1U=G
M=X>7I[?'U^?W$0`"`@$"!`0#!`4&!P<&!34!``(1`R$Q$@1!46%Q(A,%,H&1
M%*&Q0B/!4M'P,R1BX7*"DD-3%6-S-/$E!A:BLH,')C7"TD235*,79$55-G1E
MXO*SA,/3=>/S1I2DA;25Q-3D]*6UQ=7E]59F=H:6IK;&UN;V)S='5V=WAY>G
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
M(``W`"X`,`````$`.$))300&```````'```````!`0#_X1)(:'1T<#HO+VYS
M+F%D;V)E+F-O;2]X87`O,2XP+P`\/WAP86-K970@8F5G:6X])^^[OR<@:60]
M)U<U33!-<$-E:&E(>G)E4WI.5&-Z:V,Y9"<_/@H\/V%D;V)E+7AA<"UF:6QT
M97)S(&5S8STB0U(B/SX*/'@Z>&%P;65T82!X;6QN<SIX/2=A9&]B93IN<SIM
M971A+R<@>#IX87!T:STG6$U0('1O;VQK:70@,BXX+C(M,S,L(&9R86UE=V]R
M:R`Q+C4G/@H\<F1F.E)$1B!X;6QN<SIR9&8])VAT='`Z+R]W=W<N=S,N;W)G
M+S$Y.3DO,#(O,C(M<F1F+7-Y;G1A>"UN<R,G('AM;&YS.FE8/2=H='1P.B\O
M;G,N861O8F4N8V]M+VE8+S$N,"\G/@H*(#QR9&8Z1&5S8W)I<'1I;VX@86)O
M=70])W5U:60Z93@R9#5A-S@M,&5E9BTQ,61C+3@Y-S0M9F5C8F8T8V-D9C@T
M)PH@('AM;&YS.GAA<$U-/2=H='1P.B\O;G,N861O8F4N8V]M+WAA<"\Q+C`O
M;6TO)SX*("`\>&%P34TZ1&]C=6UE;G1)1#YA9&]B93ID;V-I9#IP:&]T;W-H
M;W`Z93@R9#5A-S(M,&5E9BTQ,61C+3@Y-S0M9F5C8F8T8V-D9C@T/"]X87!-
M33I$;V-U;65N=$E$/@H@/"]R9&8Z1&5S8W)I<'1I;VX^"@H\+W)D9CI21$8^
M"CPO>#IX87!M971A/@H@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@"B`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`*("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M(`H@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@"B`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`*("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@(`H@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M"B`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`*("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@(`H@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@"B`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`*
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@(`H@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@"B`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`*("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@(`H@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@"B`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`*("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@(`H@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@"B`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`*("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@(`H@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@"B`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`*("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@(`H@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@"B`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`*("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@(`H@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@"B`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`*("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@(`H@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@"B`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`*("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@(`H@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@"B`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`*("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@(`H@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@"B`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`*("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@(`H@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@"B`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@("`@
M("`@("`@("`@("`@("`*/#]X<&%C:V5T(&5N9#TG=R<_/O_N``Y!9&]B90!D
M@`````'_VP"$`!`+"PL,"Q`,#!`7#PT/%QL4$!`4&Q\7%Q<7%Q\1#`P,#`P,
M$0P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P!$0\/$1,1%1(2%10.#@X4
M%`X.#@X4$0P,#`P,$1$,#`P,#`P1#`P,#`P,#`P,#`P,#`P,#`P,#`P,#`P,
M#`P,#/_``!$(`64!H`,!(@`"$0$#$0'_W0`$`!K_Q`$_```!!0$!`0$!`0``
M```````#``$"!`4&!P@)"@L!``$%`0$!`0$!``````````$``@,$!08'"`D*
M"Q```00!`P($`@4'!@@%`PPS`0`"$0,$(1(Q!4%181,B<8$R!A21H;%"(R05
M4L%B,S1R@M%#!R624_#A\6-S-1:BLH,F1)-49$7"HW0V%])5XF7RLX3#TW7C
M\T8GE*2%M)7$U.3TI;7%U>7U5F9VAI:FML;6YO8W1U=G=X>7I[?'U^?W$0`"
M`@$"!`0#!`4&!P<&!34!``(1`R$Q$@1!46%Q(A,%,H&1%*&Q0B/!4M'P,R1B
MX7*"DD-3%6-S-/$E!A:BLH,')C7"TD235*,79$55-G1EXO*SA,/3=>/S1I2D
MA;25Q-3D]*6UQ=7E]59F=H:6IK;&UN;V)S='5V=WAY>GM\?_V@`,`P$``A$#
M$0`_`(I))*J[36?_`$P?"O\`]V5:55\_;&^'L_\`=A6D2MCU\RLDI!CG<"5+
MT+OW2@FPC24BQS>00F`),!)*R2*['M:W<6Z(:2`0=EDDDDDJ22224I))))2D
MX3)QRDI!C3L.[G68X^E8C(.)'I^TR-8/]JQ'1.ZV/RA9).F07*0W4^_U:GFJ
MW]YO?^NS\Y$2200#H6(RI>#E`T6C1F37JTC]RWZ7_@O_`(&K@R37)N@U\MO9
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
LK^9_MU_]6Q&/*X!)'HC](^0>^27`I()>^27`I)*>^27`I)*>^27`I)*?_]D`
`
#End
