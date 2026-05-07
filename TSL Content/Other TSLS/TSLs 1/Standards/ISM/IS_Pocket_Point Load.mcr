#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
05.10.2010  -  version 1.14


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 14
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2008 by
*  hsbSOFT 
*  IRELAND
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT, or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
* REVISION HISTORY
* -------------------------
*
* v1.0: 03-Aug-2008: David Rueda (dr@hsb-cad.com)
*
* v1.1: 10-Aug-2008: David Rueda (dr@hsb-cad.com)
*
* v1.3: 13-Aug-2008: David Rueda (dr@hsb-cad.com)
*
* v1.4: 02-Sep-2008: David Rueda (dr@hsb-cad.com)
*
* v1.5: 03-Sep-2008: David Rueda (dr@hsb-cad.com)
*
* v1.6: 15-Sep-2008: David Rueda (dr@hsb-cad.com)
*
* v1.7: 18-Sep-2008: David Rueda (dr@hsb-cad.com): Bugfix
*
* v1.8: 15-Oct-2008: Alberto Jena (aj@hsb-cad.com): Bugfix
*
* v1.9: 12-Nov-2008: Alberto Jena (aj@hsb-cad.com): Export the location as a No Valid Area for other TSLs
*
* v1.10: 06-Feb-2009: Alberto Jena (aj@hsb-cad.com): Bugfix with the No Valid Area for other TSLs
*
* v1.11: 04-Mar-2009: Alberto Jena (aj@hsb-cad.com): The PointLoad is assign to the new element when the element is split
*
* Modify by: Alberto Jena (aj@hsb-cad.com)
* date: 01.05.2009
* version 1.12: Uddate for the new template
*
* date: 24.02.2010
* version 1.13: Remove the option to split top and bottom plate and let the beams just strech to them
*
* date: 05.10.2010
* version 1.14: Fix issues when the beam is parallel to the element
*/

U(1,"mm");
double dTolerance=U(1);

PropDouble dTW(0,U(38),T("Timber width"));
PropInt nTimberQty(0,4,T("Number of timbers"));
nTimberQty.setDescription(T("Needed only if no beam is selected"));
PropInt nBmColor(1,32,T("Timber color"));
PropDouble dGap(1,U(2),T("Timber gap"));
PropDouble dMillDepth(2,U(10),T("Milling depth"));
PropInt nToolingIndex(2,0,T("Tooling index"));
String arSSide[]= {T("Left"),T("Right")};
int arNSide[]={_kLeft, _kRight};
PropString strSide(0,arSSide,T("Side"),0);
int nSide = arNSide[arSSide.find(strSide,0)];
String arSTurn[]= {T("Against course"),T("With course")};
int arNTurn[]={_kTurnAgainstCourse, _kTurnWithCourse};
PropString strTurn(1,arSTurn,T("Turning direction"),0);
int nTurn = arNTurn[arSTurn.find(strTurn,0)];
String arSOShoot[]= {T("No"),T("Yes")};
int arNOShoot[]={_kNo, _kYes};
PropString strOShoot(2,arSOShoot,T("Overshoot"),0);
int nOShoot = arNOShoot[arSOShoot.find(strOShoot,0)];
String arSVacuum[]= {T("No"),T("Yes")};
int arNVacuum[]={_kNo, _kYes};
PropString strVacuum(3,arSVacuum,T("Vacuum"),0);
int nVacuum = arNVacuum[arSVacuum.find(strVacuum,0)];
int nTNumber=3;
int nDispColor=3;
Display dp(nDispColor);
//For opening search
int nNumberOfBeamsToSearchAtSides=2;
double dTimbersAtSidesWidth=U(50);

PropString sDimStyle(4, _DimStyles, T("Select Dim Style"));

//Settings when beam is paralell to wall
double dMinPckDepth=U(38);//Minimal pocket depth

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if (_bOnInsert) {
	//Getting walls	
	if (insertCycleCount()>1) { eraseInstance(); return; }
	if (_kExecuteKey=="")
		showDialogOnce();
	
	PrEntity ssE("\n"+T("Select wall or set of walls"),Element());
	
	if (ssE.go())
	{
		Entity ents[0]; 
		ents = ssE.set(); 
		// turn the selected set into an array of elements
		for (int i=0; i<ents.length(); i++)
		{
			if(ents[i].bIsKindOf(Wall())){//Casting to wall
				Element el = (Element)ents[i]; // cast the entity to a element    
				_Element.append(el);
			}
		}
	}
	if(_Element.length()==0){
		eraseInstance();
		return;
	}
	int nOption=-1;
	nOption=getInt("Select insertion mode: 0 to Pick a point, 1 to select a reference beam");
	if(nOption==0){
		_Pt0=getPoint(T("Pick a reference point to create supports"));
		nTimberQty.setReadOnly(false);
	}
	else if(nOption==1){		
	_Beam.append(getBeam("Select a beam"));
		nTimberQty.setReadOnly(true);
	}
	else{
		reportMessage(T("Wrong selection on insertion type. TSL will be deleted"));
		eraseInstance();
	}
	_Map.setInt("bCreate", TRUE);


	return;
}	

if (_Element.length() == 0)
{
	reportMessage(T("No selected walls. TSL will be deleted"));
	eraseInstance(); 
	return; 
}

// Find among all the _Element entries the element which is closest to _Pt0.

// The _bOnElementListModified will be TRUE after wall-splitting-in-length, or integrate tsl as tooling to element.

if (_bOnElementListModified && (_Element.length()>1)) // at least 2 items in _Element array

{

       reportMessage("\n"+scriptName()+" bOnElementListModified value: "+_bOnElementListModified);

       

       // now find closest among these elements, for that project the point into the XY plane of each element

       int nIndexWinner = -1;

       double dDistWinner;

       for (int e=0; e<_Element.length(); e++) {

               Element elE = _Element[e];

               CoordSys csElE = elE.coordSys(_Pt0);

               Point3d ptE = csElE.ptOrg(); // project point into XY plane of elE

               PlaneProfile ppEn = PlaneProfile(elE.plEnvelope());

               // but if point is not inside the envelope, find the closest point on the envelope

               if (ppEn.pointInProfile(ptE)!=_kPointInProfile) ptE = ppEn.closestPointTo(ptE);

               double dDistE = Vector3d(ptE-_Pt0).length();

               if (nIndexWinner==-1 || dDistE<=dDistWinner) {

                       nIndexWinner = e;

                       dDistWinner = dDistE;

               }

       }

       if (nIndexWinner>0) { // the new winner is has not index 0 (or -1)

               Element elNew = _Element[nIndexWinner];

               Element elOld = _Element[0];

               reportMessage("\n"+scriptName()+" moved from "+elOld.number()+ " to "+elNew.number());

               _Element[0] = elNew; // overwrite 0 entry will replace the existing reference to elem0

       }

}


/*
if (_Beam.length() == 0 )//&& _PtG.length() == 0
{
	reportMessage(T("No selected beam or reference point. TSL will be deleted"));
	eraseInstance(); 
	return; 
}
*/
int bBeamSelected=false;
if (_Beam.length() > 0 )
{
	bBeamSelected=true;
}
//if (_PtG.length() > 0 )
//{
//	_Pt0=_PtG[0];
//}
if(nTimberQty<=0 && bBeamSelected){
	reportNotice(T("ERROR: Must imput a number valid for timber quantity. TSL will be deleted"));
	eraseInstance();
	return;
}

int bCreate=FALSE;
if (_Map.hasInt("bCreate"))
	bCreate=_Map.getInt("bCreate");

if (_bOnElementConstructed){
	bCreate=TRUE;
}

_Map.setInt("bCreate", FALSE);


//Setting timbers dimensions
if(dTW<=0){
	dTW.set(U(38));//Setting default value if prop was 0
}

double dBdIntW;//Intersecting body thickness, used to define width of body to find openings in every wall. This value will be changed by highest wall

//Sorting elements from highest to lowest. Highest wall will set if lateral timbers are needed
for(int i=0;i<_Element.length()-1;i++){
	for(int j=i+1;j<_Element.length();j++){
		if(_Element[i].ptOrg().Z()<_Element[j].ptOrg().Z()){
			Element elTmp=_Element[j];
			_Element[j]=_Element[i];
			_Element[i]=elTmp;
		}
	}	
}
int bCreateLateralTimbersOnWallsWhichDoNotIntersectBeam=false;//This will say if lateral timbers are needed or not depending on type of support needed on the highest wall (when beam is perpendicular to wall)
int bCreateInnerTimberOnWallsWhichDoNotIntersectBeam=false;//This will say if inner timbers are needed or not depending on type of support needed on the highest wall (when beam is paralell to wall)
for(int e=0;e<_Element.length();e++){

	
	Element el = _Element[e];
	setDependencyOnEntity(el);
	
	if (e==0)
		assignToElementGroup(el,TRUE,0,'E');
	//Get element's vectors. 
	CoordSys csEl = el.coordSys();
	Vector3d vx=csEl.vecX();
	Vector3d vy=csEl.vecY();
	Vector3d vz=csEl.vecZ();
	
	//Get wall length & width 
	Wall wl=(Wall)_Element[0];
	double dWallLength=abs(vx.dotProduct(wl.ptStart()-wl.ptEnd()));
	PLine plw=el.plOutlineWall();plw.vis(1);
	Point3d pts[]=plw.vertexPoints(1);
	double dWallWidth=abs(vz.dotProduct(pts[0]-pts[3]));
	Point3d ptElCen; ptElCen.setToAverage(pts);
	//Get all beams and sheetings from wall
	Sheet shAll[]=el.sheet();
	Beam bmAll[]=el.beam();	
	if (bmAll.length()<1)
	{
		Plane plnY (csEl.ptOrg(), vy);
		PlaneProfile ppBeam (plnY);
		if (bBeamSelected)
		{
			ppBeam=_Beam0.realBody().shadowProfile(plnY);
		}
		else
		{
			Point3d ptLeft=_Pt0-vx*(nTimberQty*dTW)*0.5-vz*U(400);
			Point3d ptRight=_Pt0+vx*(nTimberQty*dTW)*0.5+vz*U(400);
			LineSeg ls (ptLeft, ptRight);
			PLine plPLoad (vy);
			plPLoad.createRectangle(ls, vx, -vz);
			ppBeam.joinRing(plPLoad, FALSE);
			
		}
		
		PlaneProfile ppEl(plnY);
		ppEl.joinRing (plw, FALSE);
		ppEl.intersectWith(ppBeam);
		
		LineSeg lsDisp=ppEl.extentInDir(vx);
		LineSeg lsDisp2 (lsDisp.ptStart()-vz*abs(vz.dotProduct(lsDisp.ptStart()-lsDisp.ptEnd())), lsDisp.ptEnd()+vz*abs(vz.dotProduct(lsDisp.ptStart()-lsDisp.ptEnd())));
		LineSeg lsDisp3 (lsDisp.ptStart(), lsDisp2.ptEnd());
		
		Display dp(3);
		dp.dimStyle(sDimStyle);
		dp.draw(ppEl);
		dp.draw(lsDisp);
		dp.draw(lsDisp2);
		dp.draw("PL", lsDisp3.ptMid(), vx, -vz, 0, -1.1);		
		continue;
	}
	
	//Get all vertical and horizontal beams
	int bVerticalFound, bHorizontalFound;
	bVerticalFound = bHorizontalFound=false;
	Beam bmHorizontal, bmVertical, bmAllHalfLandings[0];
	//Find all half landing supports, and any horizontal and vertical beam
	for(int b=0; b<bmAll.length(); b++){
		Beam bmTmp=bmAll[b];
		if(bmTmp.subMap("BeamPocket").getInt("IAmHalfLandingPlate")){//Is HalfLandingPlate
			bmAllHalfLandings.append(bmTmp);
		}
		else{
			if(bmTmp.vecX().isParallelTo(vx)){//Horizontal beam found
				bmHorizontal=bmTmp;
			}			
			if(bmTmp.vecX().isParallelTo(vy)){//Vertical beam found
				bmVertical=bmTmp;
			}	
		}
	}
	
	if(!bmHorizontal.bIsValid() || !bmVertical.bIsValid()){
		reportMessage("\n"+T("At least one horizontal and one vertical beams are needed for property construction"));
		continue;//Jumps (e) to next wall
	}
	
	Beam bmAllHorizontal[]=bmHorizontal.filterBeamsParallel(bmAll);
	Beam bmAllVertical[]=bmVertical.filterBeamsParallel(bmAll);
	
	//Searching top&bottom plates
	double dTop=0;
	double dBtm=U(20000,800);
	Beam bmTop, bmBtm;
	for(int b=0;b<bmAllHorizontal.length();b++){
		Beam bmTm=bmAllHorizontal[b];
		//Top plate search
		if( bmTm.ptCen().Z() > dTop){
			bmTop=bmTm;
			dTop=bmTm.ptCen().Z();
		}
		//Bottom plate search
		if( bmTm.ptCen().Z() < dBtm){
			bmBtm=bmTm;
			dBtm=bmTm.ptCen().Z();
		}
	}
	double dTopPlateH=bmTop.dD(vy);
	double dBtmPlateH=bmBtm.dD(vy);
	//Get extreme vertex of wall along vy
	Line lnElOrgY(csEl.ptOrg(), vy);
	Point3d ptElExtY[0];
	Point3d ptElTop=bmTop.ptCen()-vy*dTopPlateH*.5;
	Point3d ptElBottom=bmBtm.ptCen()+vy*dBtmPlateH*.5;

	//Searching left&right beams
	double dLeft=U(20000,800);
	double dRight=0;
	Beam bmLeft, bmRight;
	for(int b=0;b<bmAllVertical.length();b++){
		Beam bmTm=bmAllVertical[b];
		double dD=vx.dotProduct(bmTm.ptCen()-csEl.ptOrg());//Distance from element's origin to beam center
		//Left search
		if(dD<dLeft){
			bmLeft=bmTm;
			dLeft=dD;
		}
		if(dD>dRight){
			bmRight=bmTm;
			dRight=dD;
		}
	}
	
	//Point3d ptElLeft=bmLeft.ptCen()-vx*bmLeft.dD(vx)*.5;
	//Point3d ptElRight=bmRight.ptCen()+vx*bmRight.dD(vx)*.5;
	LineSeg lsEl=el.segmentMinMax();
	Point3d ptElLeft=lsEl.ptStart();
	Point3d ptElRight=lsEl.ptEnd();

	if(bBeamSelected){
		//Get beam
		Beam bm = _Beam[0];
		_Pt0=bm.ptCen()+vz*vz.dotProduct(csEl.ptOrg()-bm.ptCen());

		//Get info from beam
		//Vectors 
		Vector3d vBmZ=bm.vecD(_ZW);//Pointing UP
		Vector3d vBmX=bm.vecX();
		Vector3d vBmY=vBmZ.crossProduct(vBmX);
		
		//Dimensions
		double dBmH= bm.dD(vBmZ);//Beam height (most aligned to _ZW)
		double dBmW= bm.dD(vBmY);//Beam height
		
		//Extreme points
		Point3d ptMaleBmTop=bm.ptCen()+vBmZ*dBmH*.5;
		Point3d ptMaleBmBottom=bm.ptCen()-vBmZ*dBmH*.5;
		
		//Create body to add BeamCut to elements
		//Tolerances (offsets) for cutting body
		double dSideTol=U(2.5)*2;//2.5mm per side
		double dTopTol=U(5);
		double dTopExOff=U(5);//Distance between pocket and half landing support
		double dBottomTol=0;
		double dLTol=U(2)*2;//2mm per extreme of beam
		//Body to cut sizes
		double dBdL=bm.dL()+dLTol;//Length
		double dBdH=dBmH+dBottomTol+dTopTol;//Height (most aligned to _ZW)
		double dBdW=dBmW+dSideTol;//Width
		//Getting BeamCut center point
		Point3d ptBmCutCen=bm.ptCen();
		//Relocating BeamCut center point to assign correctly bottom offset
		ptBmCutCen=ptBmCutCen-vBmZ*(dBottomTol/2);
		//Relocating BeamCut center point to assign correctly top offset
		ptBmCutCen=ptBmCutCen+vBmZ*(dTopTol/2);
		//BeamCut
		BeamCut bmCut(ptBmCutCen, vBmX, vBmY, vBmZ, dBdL, dBdW, dBdH);//This beamcut will work only for sheetings, but is needed as reference for some points, don't move it from here
	
		//Pocket's extreme points along vy THESE POINTS WILL SET THE AREA TO CLEAN
		Point3d ptCutExtrY[]=bmCut.cuttingBody().extremeVertices(vy);
		//Ordering points along vy
		ptCutExtrY=lnElOrgY.projectPoints(ptCutExtrY);
		ptCutExtrY=lnElOrgY.orderPoints(ptCutExtrY);
		Point3d ptCtTop=ptCutExtrY[1]; 
		ptCtTop+=vx*vx.dotProduct(bm.ptCen()-ptCtTop)+vz*vz.dotProduct(csEl.ptOrg()-ptCtTop);
		Point3d ptCtBottom=ptElBottom;
		Point3d ptCtLeft, ptCtRight;
		
		//CLASIFYING SCENARIOS
		if(bm.vecX().isPerpendicularTo(vx)){//Beam is perpendicular to wall
			//Defining if wall needs supports under beam (its planes has intersection with beam)
			int nBeamHasIntersectionWithPlane=false;
			int nZone=1;
			Plane plZn1(el.zone(nZone).ptOrg(), vz);
			PlaneProfile pp1=bmCut.cuttingBody().getSlice(plZn1);
			PLine pl1[]=pp1.allRings();
			int nRings1=pp1.numRings();
			if(nRings1>0){
				nBeamHasIntersectionWithPlane=true;
			}
			nZone=-1;
			Plane plZn_1(el.zone(nZone).ptOrg(), vz);
			PlaneProfile pp2=bmCut.cuttingBody().getSlice(plZn_1);
			PLine pl2[]=pp2.allRings();
			int nRings2=pp2.numRings();	
			if(nRings2>0){
				nBeamHasIntersectionWithPlane=true;
			}
			//Defining if wall needs to be modyfied
			if(ptElBottom.Z()>=ptMaleBmBottom.Z() //Wall is NOT under beam
				|| vx.dotProduct(bm.ptCen()-ptElLeft)<0 || vx.dotProduct(ptElRight-bm.ptCen())<0//Beam is NOT between left and right side of wall
				|| !nBeamHasIntersectionWithPlane){
					continue;//Jumps (e) to next wall
			}
			///////////////////////////////////////////////////////////////////////////OPENINGS////////////////////////////////////////////////////////////////////////////////////			
			int bOpeningFound=false;
			//Finding possible intersection with openings
			double dPossibleTimbers=dBmW/dTW;
			int nPossibleTimbers=dPossibleTimbers;
			double dPossibleExtra=dPossibleTimbers-nPossibleTimbers;
			if(dPossibleExtra>0){
				nPossibleTimbers++;
			}
			double dTotalPosSupport=nPossibleTimbers*(dTW+dGap)-dGap;
			Point3d ptStartBdInt=ptMaleBmBottom;//Start point for intersecting body;
			ptStartBdInt+=vz*vz.dotProduct(csEl.ptOrg()-ptStartBdInt);//Realign to element origin
			double dBdIntH=abs(vy.dotProduct(ptStartBdInt-ptElBottom));//Intersecting body heigth
			double dBdIntTh=U(1000);//Intersecting body thickness
			//CLASIFYING OPTIONS TO FIND BODY WIDTH
			if(e==0){//Only highest wall can say if needs lateral timbers
				if(ptMaleBmBottom.Z()>=ptElTop.Z()){//Beam is above top plate (in contact)
					dBdIntW=dTotalPosSupport;
				}	
				else if(ptElTop.Z()>ptMaleBmBottom.Z()){//Beam is below intersecting of flat with top plate
					dBdIntW=dTotalPosSupport+dTW*2;
				}
			}
			if(dBdIntW!=0){
				Body bdPossibleInt(ptStartBdInt, vx,vy,vz,dBdIntW,dBdIntH,dBdIntTh,0,-1,0);bdPossibleInt.vis();
				Opening ops[]=el.opening();
				for(int op=0;op<ops.length();op++){
					double dToShrink=dTimbersAtSidesWidth*nNumberOfBeamsToSearchAtSides;				
					PlaneProfile ppOp(ops[op].plShape(ptElCen));
					ppOp.shrink(-dToShrink);
					PLine plRings[]=ppOp.allRings();
					PLine plOp=plRings[0];
					Body bdOp(plOp, vz*el.dBeamWidth(),0);bdOp.vis(3);
					if(bdOp.hasIntersection(bdPossibleInt)){
						bOpeningFound=true;
					}
				}
			}
			///////////////////////////////////////////////////////////////////////////OPENINGS END ///////////////////////////////////////////////////////////////////////////			//Defining if beam intersects wall (Beams cuts wall)

			int bBeamIntersectsWall=false;
			Point3d ptElLowerLeftCorner=ptElLeft+vy*vy.dotProduct(ptElBottom-ptElLeft);
			Point3d ptElUpperRightCorner=ptElRight+vy*vy.dotProduct(ptElTop-ptElRight);
			PLine plElFront; plElFront.createRectangle(LineSeg(ptElLowerLeftCorner, ptElUpperRightCorner),vx,vy);
			Body bdElFront(plElFront, vz*dWallWidth,0);
			if(bdElFront.hasIntersection(bm.realBody())){
				bBeamIntersectsWall=true;
			}
			if(bBeamIntersectsWall){
			//Applying milling
				//Zone 1
				PLine plMill1=pl1[0];
				PLine plMl=plMill1;
				plMl.reverse();
				Map mpMill;
				mpMill.setPLine("plOp", plMl);
				_Map.setMap("mpMill", mpMill);
				ElemMill mill1 (nZone, plMill1, dMillDepth, nToolingIndex, nSide, nTurn, nOShoot);
				mill1.setVacuum(nVacuum);
				el.addTool(mill1);
				//Zone -1
				PLine plMill2=pl2[0];
				ElemMill mill2(nZone, plMill2, dMillDepth, nToolingIndex, nSide, nTurn, nOShoot);
				mill2.setVacuum(nVacuum);
				el.addTool(mill2);
				//Cutting sheets
				if(nBeamHasIntersectionWithPlane){
					bmCut.addMeToGenBeamsIntersect(shAll);
				}
			}
			//Create timbers under beam
			Beam bmTimbersCreated[0];
			double dTimbers=dBmW/dTW;
			int nTimbers=dTimbers;
			double dExtra=dTimbers-nTimbers;
			if(dExtra>0){
				nTimbers++;
			}
			double dTotalSupport=nTimbers*(dTW+dGap)-dGap;
			Point3d ptStart=bm.ptCen()-vy*dBmH*.5-vx*(dTotalSupport*.5);//Start point to insertions;
			if(!bBeamIntersectsWall){//Beam does not intersects wall
				ptStart+=vy*(vy.dotProduct(ptElTop-ptStart)); 
			}				
			ptStart+=vz*vz.dotProduct(csEl.ptOrg()-ptStart);//Realign to element origin
			double dTH=abs(vy.dotProduct(ptElBottom-ptStart));//Timber height
			double dTTh=el.dBeamWidth();//Timber thickness
			int bDisplayWithHalfLandingSupport=false;
			//Creating timbers under beam
			if (bCreate) {
				if(!bOpeningFound){
					for(int i; i<nTimbers;i++){
						Beam bmTimber;
						bmTimber.dbCreate(ptStart, vy, vz, vx, dTH, dTTh, dTW, -1, -1, 1);
						if(bBeamIntersectsWall){
							bmTimber.stretchDynamicTo(bm);
						}
						else{
							Cut ctTop(ptElTop, vy);
							bmTimber.addToolStatic(ctTop,1);
						}
						bmTimber.setBeamCode(nTNumber);
						bmTimber.setColor(nBmColor);
						bmTimber.assignToElementGroup(el,TRUE,0,'E');
						bmTimbersCreated.append(bmTimber);
						ptStart+=vx*(dTW+dGap);
					}
				}
			}		
			//CLASIFYING OPTIONS
			if(abs(ptMaleBmBottom.Z()-ptElTop.Z())<=0.01){//Beam is above top plate (in contact)
				ptCtLeft=bm.ptCen()-vx*dTotalSupport*.5;
				ptCtRight=bm.ptCen()+vx*dTotalSupport*.5;
			}	
			else if(ptElTop.Z()>ptMaleBmBottom.Z()){//Beam is below intersecting of flat with top plate
				bCreateLateralTimbersOnWallsWhichDoNotIntersectBeam=true;
				double dExH=0;//Extra height of timbers at sides of beam (distance added from beam's top point)
				int bAddTimberWidth=false;//To set top point of cut (Reference to split horizontal beams or not)
				int bCreateHalfLandingSupport=false;//Flag to create horizontal beam on top
				if(abs(ptMaleBmTop.Z()-ptElTop.Z())<dTolerance){//Beam is at same height with top plate (flat)
					dExH=0;
				}
				else if(ptElTop.Z()>ptMaleBmBottom.Z()){//Beam is below or intersecting top plate
					dExH=dTopTol+dTopExOff;
					Point3d ptTopOfHalfLanding=bm.ptCen()+vBmZ*(dBmH*.5+dExH+dTW);
						if((ptElTop.Z()-ptTopOfHalfLanding.Z())>=dTopPlateH){//There is room for half landing support
						bAddTimberWidth=true;
						bCreateHalfLandingSupport=true;	
						bDisplayWithHalfLandingSupport=true;		
					}
					else{// No room for half landing support, lateral timbers must be wall height
						dExH=vy.dotProduct(ptElTop-ptMaleBmTop);
					}
				}
				ptCtTop=ptMaleBmTop+vy*(dExH+dTW*bAddTimberWidth)+vz*vz.dotProduct(csEl.ptOrg()-ptMaleBmTop);
				if(!bBeamIntersectsWall){
					ptCtTop+=vy*vy.dotProduct(ptElTop-ptCtTop);
				}
				if(bOpeningFound){
					continue;//Next element
				}
				//Create timbers at sides of beam
				if (bCreate){
					//Left timber
					ptStart=bm.ptCen()+vy*dBmH*.5-vx*(dTotalSupport*.5+dGap);
					//Realign to element origin
					ptStart+=vz*vz.dotProduct(csEl.ptOrg()-ptStart);
					//Displace ptStart along vy 
					ptStart+=vy*dExH;
					//Set new height (for both lateral timbers)
					dTH=vy.dotProduct(ptStart-ptElBottom);
					Beam bmLfTimber;
					bmLfTimber.dbCreate(ptStart, vy, vz, vx, dTH, dTTh, dTW, -1, -1, -1);
					bmLfTimber.setBeamCode(nTNumber);
					bmLfTimber.setColor(nBmColor);
					bmLfTimber.assignToElementGroup(el,TRUE,0,'E');
					bmTimbersCreated.append(bmLfTimber);
					//Right timber
					ptStart=bm.ptCen()+vy*dBmH*.5+vx*(dTotalSupport*.5+dGap);
					//Realign to element origin
					ptStart+=vz*vz.dotProduct(csEl.ptOrg()-ptStart);
					//Displace ptStart along vy 
					ptStart+=vy*dExH;
					Beam bmRtTimber;
					bmRtTimber.dbCreate(ptStart, vy, vz, vx, dTH, dTTh, dTW, -1, -1, 1);
					bmRtTimber.setBeamCode(nTNumber);
					bmRtTimber.setColor(nBmColor);
					bmRtTimber.assignToElementGroup(el,TRUE,0,'E');
					bmTimbersCreated.append(bmRtTimber);
					//Half landing support
					if(bCreateHalfLandingSupport){
						ptStart=bm.ptCen()+vy*dBmH*.5;
						//Realign to element origin
						ptStart+=vz*vz.dotProduct(csEl.ptOrg()-ptStart);
						//Displace ptStart along vy 
						ptStart+=vy*dExH;
						Beam bmHalfLnd;
						double dHlfLndW=dTW;
						bmHalfLnd.dbCreate(ptStart, vx, vy, vz, dTotalSupport+(dTW+dGap)*2, dHlfLndW, dTTh, 0, 1, -1);
						bmHalfLnd.setBeamCode(nTNumber);
						bmHalfLnd.setColor(nBmColor);
						bmHalfLnd.assignToElementGroup(el,TRUE,0,'E');	
						bmTimbersCreated.append(bmHalfLnd);				
						Map mapBm;
						mapBm.setInt("IAmHalfLandingPlate", true);
						mapBm.setInt("dontAddMeBeamCut", true);
						bmHalfLnd.setSubMap("BeamPocket",mapBm);
						//Check if was already created
						int bErase=false;
						for(int b=0; b<bmAllHalfLandings.length(); b++){
							Beam bmTmp=bmAllHalfLandings[b];
							if(bmTmp.realBody().hasIntersection(bmHalfLnd.realBody())){
								bErase=true;
							}
						}
						if(bErase){
							bmHalfLnd.dbErase();
						}
					}
				}
				ptCtLeft=bm.ptCen()-vx*(dTotalSupport*.5+dTW+dGap);
				ptCtRight=bm.ptCen()+vx*(dTotalSupport*.5+dTW+dGap);
			}
			else if(!bBeamIntersectsWall ){//Wall is below beam but not intersecting it (Needs support anyway, but not cuts, just splits)
				if(bOpeningFound){
					continue;//Next element
				}
				if(bCreateLateralTimbersOnWallsWhichDoNotIntersectBeam){
					//Create timbers at sides of beam
					if (bCreate) {
						//Left timber
						ptStart=bm.ptCen()+vy*dBmH*.5-vx*(dTotalSupport*.5+dGap);
						//Realign to element origin
						ptStart+=vz*vz.dotProduct(csEl.ptOrg()-ptStart);
						//Displace ptStart along vy 
						ptStart+=vy*vy.dotProduct(ptElTop-ptStart);
						//Set new height (for both lateral timbers)
						dTH=vy.dotProduct(ptStart-ptElBottom);
						Beam bmLfTimber;
						bmLfTimber.dbCreate(ptStart, vy, vz, vx, dTH, dTTh, dTW, -1, -1, -1);
						bmLfTimber.setBeamCode(nTNumber);
						bmLfTimber.setColor(nBmColor);
						bmLfTimber.assignToElementGroup(el,TRUE,0,'E');
						bmTimbersCreated.append(bmLfTimber);
						//Right timber
						ptStart=bm.ptCen()+vy*dBmH*.5+vx*(dTotalSupport*.5+dGap);
						//Realign to element origin
						ptStart+=vz*vz.dotProduct(csEl.ptOrg()-ptStart);
						//Displace ptStart along vy 
						ptStart+=vy*vy.dotProduct(ptElTop-ptStart);
						Beam bmRtTimber;
						bmRtTimber.dbCreate(ptStart, vy, vz, vx, dTH, dTTh, dTW, -1, -1, 1);
						bmRtTimber.setBeamCode(nTNumber);
						bmRtTimber.setColor(nBmColor);
						bmRtTimber.assignToElementGroup(el,TRUE,0,'E');
						bmTimbersCreated.append(bmRtTimber);
					}
					ptCtLeft=bm.ptCen()-vx*(dTotalSupport*.5+dTW+dGap);
					ptCtRight=bm.ptCen()+vx*(dTotalSupport*.5+dTW+dGap);
				}
				else{
					ptCtLeft=bm.ptCen()-vx*(dTotalSupport*.5);
					ptCtRight=bm.ptCen()+vx*(dTotalSupport*.5);
				}
			}
			ptCtLeft.vis();ptCtRight.vis();
			//VERTICAL BEAMS
			BeamCut bmCtAll(ptCtTop+vz*dTolerance, vx, vy, vz, abs(vx.dotProduct(ptCtLeft-ptCtRight)) , abs(vy.dotProduct(ptCtTop-ptCtBottom)), el.dBeamWidth()+dTolerance*2, 0, -1, -1);
			if (bCreate) {
				for(int b=0; b<bmAllVertical.length(); b++){
					int bErase=true;
					Beam bmTmp=bmAllVertical[b];
					Body bdBm=bmTmp.envelopeBody();
					if(bmCtAll.cuttingBody().hasIntersection(bdBm)){
						for(int d=0; d<bmTimbersCreated.length(); d++){
							Beam bmTimber=bmTimbersCreated[d];
							if(bmTmp==bmTimber){
								bErase=false;
							}
						}
						if(bErase){
							bmTmp.dbErase();
						}
					}
				}
			}
				
			//Splitting necessary beams on recalc
			Beam bmToSplit[0];
			if (bCreate) {
				//Searching beams which pocket will cut but also split
				for(int b=0; b<bmAllHorizontal.length(); b++){
					Beam bmTmp=bmAllHorizontal[b];
					//Vertical points
					Point3d ptBmExtrY[]=bmTmp.envelopeBody().extremeVertices(vy);
					//Ordering points along vy	
					ptBmExtrY=lnElOrgY.projectPoints(ptBmExtrY);
					ptBmExtrY=lnElOrgY.orderPoints(ptBmExtrY);
					Point3d 	ptBmBottom=ptBmExtrY[0];
					Point3d 	ptBmTop=ptBmExtrY[1];
					//Horizontal points
					Point3d ptBmExtrX[]=bmTmp.envelopeBody().extremeVertices(vx);
					//Ordering points along vy	
					Line lnElOrgX(csEl.ptOrg(), vx);
					ptBmExtrX=lnElOrgX.projectPoints(ptBmExtrX);
					ptBmExtrX=lnElOrgX.orderPoints(ptBmExtrX);
					ptBmExtrX=(Line(bmTmp.ptCen(), bmTmp.vecX())).projectPoints(ptBmExtrX);
					Point3d 	ptBmLeft=ptBmExtrX[0];
					Point3d 	ptBmRight=ptBmExtrX[1];
					int bIsHalfLnd=bmTmp.subMap("BeamPocket").getInt("IAmHalfLandingPlate");
					if(ptBmBottom.Z()>=ptCtBottom.Z() && ptBmTop.Z()<=ptCtTop.Z()//Both points of beam are between or same than points of pocket along vy
						&& vx.dotProduct(ptBmLeft-csEl.ptOrg())<vx.dotProduct(ptCtLeft-csEl.ptOrg()) && vx.dotProduct(ptCtRight-csEl.ptOrg()) < vx.dotProduct(ptBmRight-csEl.ptOrg())
						&& !bIsHalfLnd){ //Beam is not half landing support
							bmToSplit.append(bmTmp);
					}
				}
				for(int b=0; b<bmToSplit.length(); b++){
					//Sorting split points along bm.vecX()
					Beam bmTmp=bmToSplit[b];
					Body bdBmTmp=bmTmp.realBody();
					Body bdToSubstract=bdBmTmp;
					bdToSubstract.intersectWith(bmCtAll.cuttingBody());
					Line lnBmVecX(bmTmp.ptCen(), bmTmp.vecX());
					Point3d ptBmExtX[]=bdToSubstract.extremeVertices(bmTmp.vecX());
					if(ptBmExtX.length()>1){
						ptBmExtX=lnBmVecX.orderPoints(ptBmExtX);
						Point3d ptTo=ptBmExtX[0];//ptTo.vis();
						Point3d ptFrom=ptBmExtX[1];//ptFrom.vis();
						bmTmp.dbSplit(ptFrom, ptTo);		
					}
				}
			}
			//Adding cut to horizontal beams that won't be splitted
			if(bBeamIntersectsWall){//Only necessary when beam intersects wall
				Beam bmToAddBmCut[0];
				for(int b=0;b<bmAllHorizontal.length();b++){
					Beam bmTmp=bmAllHorizontal[b];
					Point3d ptBmTmpTop=bmTmp.ptCen()+vy*bmTmp.dD(vy)*.5;
					Point3d ptBmTmpBottom=bmTmp.ptCen()-vy*bmTmp.dD(vy)*.5;
					if(ptBmTmpBottom.Z()<ptCtTop.Z() && ptBmTmpTop.Z()>ptCtTop.Z()){//ptCtTop is between horizontal beam points along vy
						bmToAddBmCut.append(bmTmp);
					}	
				}
				bmCtAll.addMeToGenBeamsIntersect(bmToAddBmCut);
			}
	
			//Displaying
			_Pt0=ptMaleBmTop;
			_Pt0+=vz*vz.dotProduct(ptElCen-_Pt0);
			Point3d ptRef=_Pt0+vy*bDisplayWithHalfLandingSupport*(dTopTol+dTopExOff+dTW);
			dTotalSupport=dTotalSupport+dTW*bCreateLateralTimbersOnWallsWhichDoNotIntersectBeam*2;
			double dRecSide=dTotalSupport;
			double dTh=U(5);
			PLine plDisplX(vy);ptRef.vis();
			plDisplX.addVertex(ptRef+vx*(dTotalSupport*.5+dTh+dGap)+vz*dWallWidth*.5);
			plDisplX.addVertex(ptRef-vx*(dTotalSupport*.5+dTh+dGap)+vz*dWallWidth*.5);
			plDisplX.addVertex(ptRef-vx*(dTotalSupport*.5+dTh+dGap)-vz*dWallWidth*.5);
			plDisplX.addVertex(ptRef+vx*(dTotalSupport*.5+dTh+dGap)-vz*dWallWidth*.5);
			plDisplX.close();
			Map mpPL;
			mpPL.setPLine("plPointLoad", plDisplX);
			_Map.setMap("mpPL", mpPL);
			plDisplX.addVertex(ptRef+vx*(dTotalSupport*.5+dTh+dGap)-vz*dWallWidth*.5);
			plDisplX.addVertex(ptRef-vx*(dTotalSupport*.5+dTh+dGap)+vz*dWallWidth*.5);
			plDisplX.addVertex(ptRef+vx*(dTotalSupport*.5+dTh+dGap)+vz*dWallWidth*.5);
			plDisplX.addVertex(ptRef-vx*(dTotalSupport*.5+dTh+dGap)-vz*dWallWidth*.5);
			dp.draw(plDisplX);
			PLine plDispl(vz);
			plDispl.addVertex(ptRef-vx*(dTotalSupport*.5+dTh+dGap)-vy*dRecSide);
			plDispl.addVertex(ptRef-vx*(dTotalSupport*.5+dTh+dGap));
			plDispl.addVertex(ptRef+vx*(dTotalSupport*.5+dTh+dGap));
			plDispl.addVertex(ptRef+vx*(dTotalSupport*.5+dTh+dGap)-vy*dRecSide);
			plDispl.addVertex(ptRef+vx*(dTotalSupport*.5+dGap)-vy*dRecSide);
			plDispl.addVertex(ptRef+vx*(dTotalSupport*.5+dGap)-vy*dTh);
			plDispl.addVertex(ptRef-vx*(dTotalSupport*.5+dGap)-vy*dTh);
			plDispl.addVertex(ptRef-vx*(dTotalSupport*.5+dGap)-vy*(dRecSide));
			plDispl.close();
			plDispl.transformBy(vz*dWallWidth*.5);
			dp.draw(plDispl);
			plDispl.transformBy(-vz*dWallWidth);
			dp.draw(plDispl);		
		}
		else if(bm.vecX().isParallelTo(vx)){//Beam is paralell to wall
			Vector3d vElXtoBm=vx;//Element's X vector pointing to beam
			Vector3d vBmtoWall(csEl.ptOrg()-bm.ptCen());//From beam to wall
			Vector3d vBmX=bm.vecX();//Beam vecX()
			Vector3d vBmZ=bm.vecD(_ZW);//Vector from beam pointing UP
			double dBmH=bm.dD(vBmZ);
			if(vBmtoWall.dotProduct(vBmX)<0){
				vBmX=-vBmX;//Points to wall
			}
			if(vElXtoBm.dotProduct(vBmX)>0){
				vElXtoBm=-vElXtoBm;
			}
			Point3d ptBmTopCorner=bm.ptCen()-vElXtoBm*bm.dL()*.5+vBmZ*dBmH*.5;//Corner top corner INSIDE wall
	
			//Defining if wall needs supports under beam (its planes has intersection with beam)
			int nBeamHasIntersectionWithPlane=false;
			PlaneProfile ppEl(el.plOutlineWall());
			Plane plnY(el.ptOrg(), el.vecY());
			PlaneProfile ppBm(bm.realBody().shadowProfile(plnY));
			ppBm.intersectWith(ppEl);
			ppBm.vis(1);
			if (ppBm.area()/(U(1)*U(1))>U(25,1))
				nBeamHasIntersectionWithPlane=true;
			/*
			int nZone=1;
			Plane plZn1(el.zone(nZone).ptOrg(), vz);
			PlaneProfile pp1=bmCut.cuttingBody().getSlice(plZn1);
			PLine pl1[]=pp1.allRings();
			int nRings1=pp1.numRings();
			if(nRings1>0){
				nBeamHasIntersectionWithPlane=true;
			}
			nZone=-1;
			Plane plZn_1(el.zone(nZone).ptOrg(), vz);
			PlaneProfile pp2=bmCut.cuttingBody().getSlice(plZn_1);
			PLine pl2[]=pp2.allRings();
			int nRings2=pp2.numRings();	
			if(nRings2>0){
				nBeamHasIntersectionWithPlane=true;
			}
			*/
			
			//Defining if wall needs to be modyfied
			if(ptElBottom.Z()>=ptMaleBmBottom.Z() //Wall is NOT under beam
				|| vx.dotProduct(ptBmTopCorner-ptElLeft)<0 || vx.dotProduct(ptElRight-ptBmTopCorner)<0//ptBmTopCorner is NOT between left and right side of wall
				|| !nBeamHasIntersectionWithPlane){
					continue;//Jumps (e) to next wall
			}
			
			//Getting depth of beam in wall
			Point3d ptBmEndinWall=bm.ptCen()+vBmX*bm.dL()*.5;//-vBmZ*dBmH*.5;
			LineSeg lsBm=ppBm.extentInDir(vx);
			double dDepth=abs(vx.dotProduct(lsBm.ptStart()-lsBm.ptEnd()));
			if(dDepth<dMinPckDepth){//Not the minimal
				dDepth=dMinPckDepth;
			}
			
			/*
			ptBmEndinWall.vis(1);
			double dDepth=dWallLength*.5-abs(vx.dotProduct(ptElCen-ptBmEndinWall));
			if(dDepth<dMinPckDepth){//Not the minimal
				dDepth=dMinPckDepth;
			}
			*/
			
			///////////////////////////////////////////////////////////////////////////OPENINGS////////////////////////////////////////////////////////////////////////////////////			
			int bOpeningFound=false;
			//Setting possible number of timbers to be created
			double dPossibleTimbers=(dDepth/dTW);
			int nPossibleTimbers=dPossibleTimbers;
			double dPossibleExtra=dPossibleTimbers-nPossibleTimbers;
			if(dPossibleExtra>U(1,0.1)){
				nPossibleTimbers++;
			}
			double dTotalPosSupport=nPossibleTimbers*dTW;		
			//Defining types of insertion
			LineSeg lnSides(ptElLeft,ptElRight);ptElLeft.vis(3);ptElRight.vis(3);
			Point3d ptSidesMiddle=lnSides.ptMid();ptSidesMiddle.vis(3);
			Point3d ptElCorner=ptSidesMiddle+vElXtoBm*(abs(vx.dotProduct(ptElLeft-ptElRight)))*.5+vy*(vy.dotProduct(ptElTop-ptSidesMiddle));
			ptElCorner.vis();
			//CLASIFYING OPTIONS TO FIND BODY WIDTH
			if(e==0){//Only highest wall can say if needs lateral timbers
				if(abs(vy.dotProduct(ptMaleBmTop-ptElCorner))<=dTopPlateH+dTolerance){//Beam is at same heigth wit top plate (flat)
					dTotalPosSupport=dTotalPosSupport+dTW;
				}
				else if(ptElCorner.Z()-ptMaleBmTop.Z()>dTopPlateH ){//Beam is under top plate
					dTotalPosSupport=dTotalPosSupport+dTW;
				}
			}
			dBdIntW=dTotalPosSupport;
			Point3d ptStartBdInt=ptBmTopCorner-vy*dBmH;//Start point for intersecting body;
			ptStartBdInt+=vz*vz.dotProduct(csEl.ptOrg()-ptStartBdInt);//Realign to element origin
			ptStartBdInt+=vx*vx.dotProduct(ptElCorner-ptStartBdInt);//Realign to element origin
			double dBdIntH=abs(vy.dotProduct(ptStartBdInt-ptElBottom));//Intersecting body heigth
			double dBdIntTh=U(1000);//Intersecting body thickness
			if(dBdIntW!=0){
				Vector3d vBdX=vElXtoBm;
				Vector3d vBdY=vy;
				Vector3d vBdZ=vBdX.crossProduct(vBdY);
				Body bdPossibleInt(lsBm.ptMid(),vBdX,vBdY,vBdZ,dBdIntW,dBdIntH,dBdIntTh,-1,-1,0);bdPossibleInt.vis();//ptStartBdInt
				Opening ops[]=el.opening();
				for(int op=0;op<ops.length();op++){
					double dToShrink=dTimbersAtSidesWidth*nNumberOfBeamsToSearchAtSides;				
					PlaneProfile ppOp(ops[op].plShape(ptElCen));
					ppOp.shrink(-dToShrink);
					PLine plRings[]=ppOp.allRings();
					PLine plOp=plRings[0];
					Body bdOp(plOp, vz*el.dBeamWidth(),0);bdOp.vis(3);
					if(bdOp.hasIntersection(bdPossibleInt)){
						bOpeningFound=true;
					}
				}
			}
			///////////////////////////////////////////////////////////////////////////OPENINGS END///////////////////////////////////////////////////////////////////////////			

			//Checking that beam intersects wall
			Body bdEl(plw, vy*abs(vy.dotProduct(ptElTop-csEl.ptOrg())),1);//Element's body
			Body bmBodyMoved=bm.envelopeBody(); bmBodyMoved.transformBy(vy*-dTolerance);//Beam body, slightly moved down to check intersection with wall
			int bWallinContactWithBeam=false;
			if(bdEl.hasIntersection(bmBodyMoved)){//Beam is not intersecting wall
				bWallinContactWithBeam=true;
			}
			BeamCut bmCutParalell(bm.ptCen(), el.vecX(), el.vecY(), el.vecZ(), bm.dL(), bm.dD(vy), bm.dD(vz), 0, 0, 0); 
			//Cutting sheets
			if(bWallinContactWithBeam){
				bmCutParalell.addMeToGenBeamsIntersect(shAll);
			}
			PLine plPckt;
			Point3d ptDsCorner=ptElCen+vElXtoBm*dWallLength*.5+vy*((abs(vy.dotProduct(ptMaleBmBottom-ptElCen))));
			LineSeg lnDisp(ptDsCorner,ptDsCorner-vElXtoBm*dDepth+vy*bm.dD(vy));
			plPckt.createRectangle(lnDisp, vx, vy);
			Body bdPocket(plPckt, vz*el.dBeamWidth(),0);bdPocket.vis(1);
			//Setting number of timbers to be created
			double dTimbers=(dDepth/dTW);
			int nTimbers=dTimbers;
			double dExtra=dTimbers-nTimbers;
			if(dExtra>U(1,0.1)){
				nTimbers++;
			}
			//Defining types of insertion
			int bCreateInnerTimber=false;
			int bCreateOuterTimber=false;
			int bMoveptCtTop=false;
			int bCreateHorizontal=false;
			if(abs(vy.dotProduct(ptMaleBmTop-ptElCorner))<=dTopPlateH+dTolerance){//Beam is at same heigth wit top plate (flat)
				bCreateInnerTimber=true;
				bMoveptCtTop=true;
			}
			else if(ptElCorner.Z()-ptMaleBmTop.Z()>dTopPlateH ){//Beam is under top plate
				bCreateInnerTimber=true;
				bCreateOuterTimber=true;
				//Checking if horizontal support on beam is necessary
				double dOutterTH=ptElCorner.Z()-ptMaleBmTop.Z();//Outter timber lenght
				double dSpaceAvailable=dOutterTH-dTopPlateH;
				if(dSpaceAvailable>=dTW){//Space enough to place horizontal beam
					bCreateHorizontal=true;
				}
			}	
			if(bOpeningFound){
				continue;//Jump to next element
			}
			
			//Displaying		
			double dTotalSupport=dWallLength*.5-abs(vx.dotProduct(ptElCen-ptBmEndinWall));
			Point3d ptRef=ptBmTopCorner+vElXtoBm*dTotalSupport*.5;
			double dRecSide=dTotalSupport;
			double dTh=U(5);
			PLine plDisplX(vy);
			plDisplX.addVertex(ptRef+vx*(dTotalSupport*.5+dTh)+vz*dBmW*.5);
			plDisplX.addVertex(ptRef-vx*(dTotalSupport*.5+dTh)+vz*dBmW*.5);
			plDisplX.addVertex(ptRef-vx*(dTotalSupport*.5+dTh)-vz*dBmW*.5);
			plDisplX.addVertex(ptRef+vx*(dTotalSupport*.5+dTh)-vz*dBmW*.5);
			plDisplX.close();
			Map mpPL;
			mpPL.setPLine("plPointLoad", plDisplX);
			_Map.setMap("mpPL", mpPL);
			plDisplX.addVertex(ptRef+vx*(dTotalSupport*.5+dTh)-vz*dBmW*.5);
			plDisplX.addVertex(ptRef-vx*(dTotalSupport*.5+dTh)+vz*dBmW*.5);
			plDisplX.addVertex(ptRef+vx*(dTotalSupport*.5+dTh)+vz*dBmW*.5);
			plDisplX.addVertex(ptRef-vx*(dTotalSupport*.5+dTh)-vz*dBmW*.5);
			dp.draw(plDisplX);
			PLine plDispl(vz);
			plDispl.addVertex(ptRef-vx*(dTotalSupport*.5+dTh)-vy*dRecSide);
			plDispl.addVertex(ptRef-vx*(dTotalSupport*.5+dTh));
			plDispl.addVertex(ptRef+vx*(dTotalSupport*.5+dTh));
			plDispl.addVertex(ptRef+vx*(dTotalSupport*.5+dTh)-vy*dRecSide);
			plDispl.addVertex(ptRef+vx*(dTotalSupport*.5)-vy*dRecSide);
			plDispl.addVertex(ptRef+vx*(dTotalSupport*.5)-vy*dTh);
			plDispl.addVertex(ptRef-vx*(dTotalSupport*.5)-vy*dTh);
			plDispl.addVertex(ptRef-vx*(dTotalSupport*.5)-vy*(dRecSide));
			plDispl.close();
			plDispl.transformBy(vz*dBmW*.5);
			dp.draw(plDispl);
			plDispl.transformBy(-vz*dBmW);
			dp.draw(plDispl);
	
			//Creating timbers
			if (bCreate)
			{
				Beam bmCreated[0];
				Beam bmHorizontalCreated;
				Point3d ptStart=ptElCen+vElXtoBm*dWallLength*.5;
				ptStart+=vy*vy.dotProduct(ptElBottom-ptStart);
				double dTH=U(50);//Just a value, won't matter because timber will be dynamically stretched
				double dTTh=el.dBeamWidth();
				Vector3d vTx=vy;
				Vector3d vTy=vElXtoBm;
				Vector3d vTz=vy.crossProduct(vTy);		
				Body bdAllTimberscreated;//This body will represent the whole area to be cleaned
				bdAllTimberscreated.addPart(bdPocket);
				double dDistanceToAddCutToHorizontalBeams;
				for(int i; i<nTimbers;i++){
					Beam bmTimber;
					bmTimber.dbCreate(ptStart, vTx, vTy, vTz, dTH, dTW, dTTh, 1, -1, -0);
					if(bWallinContactWithBeam){
						bmTimber.stretchDynamicTo(bm);
					bmTimber.setColor(nBmColor);
					}
					else{
						Cut ctTop(ptElTop, vy);
						bmTimber.addToolStatic(ctTop,1);//MUST BE STATIC
					}				
					bmTimber.setBeamCode(nTNumber);
					bmTimber.setColor(nBmColor);
					bmTimber.assignToElementGroup(el,TRUE,0,'E');
					bmCreated.append(bmTimber);
					bdAllTimberscreated.addPart(bmTimber.realBody());
					dDistanceToAddCutToHorizontalBeams=dDistanceToAddCutToHorizontalBeams+dTW;
					ptStart+=-vElXtoBm*dTW;
				}			
				if(bCreateInnerTimber || bCreateInnerTimberOnWallsWhichDoNotIntersectBeam){
					Beam bmTimber;
					bmTimber.dbCreate(ptStart, vTx, vTy, vTz, dTH, dTW, dTTh, 1, -1, -0);
					if(bWallinContactWithBeam){
						Cut ctT(ptElCorner ,vy);//-vy*dTopPlateH
						bmTimber.addToolStatic(ctT,1);//MUST BE STATIC
					}
					else{
						Cut ctT(ptElCorner,vy);
						bmTimber.addToolStatic(ctT,1);//MUST BE STATIC
					}
					bmTimber.setBeamCode(nTNumber);
					bmTimber.setColor(nBmColor);
					bmTimber.assignToElementGroup(el,TRUE,0,'E');
					bmCreated.append(bmTimber);
					//dDistanceToAddCutToHorizontalBeams=dDistanceToAddCutToHorizontalBeams+dTW;
					bdAllTimberscreated.addPart(bmTimber.realBody());	
					bCreateInnerTimberOnWallsWhichDoNotIntersectBeam=true;
				}
				if(bCreateOuterTimber){
					ptStart=ptElCen+vElXtoBm*(dWallLength*.5)+vy*vy.dotProduct(ptMaleBmTop-ptElCen);
					Beam bmTimber;
					bmTimber.dbCreate(ptStart, vTx, vTy, vTz, dTH, dTW, dTTh, 1, -1, -0);
					Cut ctT(ptElCorner,vy);
					bmTimber.addToolStatic(ctT,1);
					bmTimber.setBeamCode(nTNumber);
					bmTimber.setColor(nBmColor);
					bmTimber.assignToElementGroup(el,TRUE,0,'E');
					bmCreated.append(bmTimber);
					bdAllTimberscreated.addPart(bmTimber.realBody());	
					if(bCreateHorizontal){
						Beam bmOutterTimber=bmCreated[bmCreated.length()-1];
						Beam bmInnerTimber=bmCreated[bmCreated.length()-2];
						Point3d ptHrStart=ptBmTopCorner;
						Vector3d vHx=vElXtoBm;
						Vector3d vHy=vy;
						Vector3d vHz=vHx.crossProduct(vHy);	
						Beam bmHorz;
						bmHorz.dbCreate(ptHrStart, vHx,vHy,vHz,dTH,dTW,dTTh,1,1,0);
						bmHorz.stretchDynamicTo(bmInnerTimber);
						bmHorz.stretchDynamicTo(bmOutterTimber);
						bmHorz.setBeamCode(nTNumber);
						bmHorz.setColor(nBmColor);
						bmHorz.assignToElementGroup(el,TRUE,0,'E');
						bmCreated.append(bmHorz);
						bdAllTimberscreated.addPart(bmHorz.realBody());	
						bmHorizontalCreated=bmHorz;
					}
				}
				//Deleting all horizontal beams in created horizontal support area
				if(bCreateHorizontal){
					for(int b=0;b<bmAllHorizontal.length();b++){
						Beam bmTmp=bmAllHorizontal[b];
						Body bdBmTmp=bmTmp.envelopeBody();
						if(bmHorizontalCreated.realBody().hasIntersection(bdBmTmp)){//Beam is in contact with created beams, must be erased
							bmTmp.dbErase();
						}
					}		
				}
				//Applying cut to horizontal beams
				//Cut for all horizontal beams intersecting area but top plate
				Point3d ptCt=ptElCorner-vElXtoBm*dDistanceToAddCutToHorizontalBeams;
				ptElCorner.vis(2);
				ptCt.vis(2);
				Cut ct(ptCt, vElXtoBm);
				//Cut for top plate
				Point3d ptCtTop=ptCt;
				if(bMoveptCtTop){
					ptCtTop+=vElXtoBm*dTW;
				}
				if(bCreateOuterTimber){
					ptCtTop=ptElCorner-vElXtoBm*dTW;
				}
				Cut ctTop(ptCtTop, vElXtoBm);
				for(int b=0;b<bmAllHorizontal.length();b++){
					Beam bmTmp=bmAllHorizontal[b];
					Body bdBmTmp=bmTmp.envelopeBody();
					if(bdAllTimberscreated.hasIntersection(bdBmTmp)){//Beam is in contact with created beams, must be cut
						Point3d ptBmTmpTop=bmTmp.ptCen()+vy*bmTmp.dD(vy)*.5;
						if(abs(vy.dotProduct(ptElCorner-ptBmTmpTop))>dTolerance){//NOT TOP PLATE (Can't just take bmTop (element's top beam because it can be splitted))
							bmTmp.addToolStatic(ct,1);//Must be static
						}
						else{//Top  plate intersecting area
							bmTmp.addToolStatic(ctTop,1);//Must be static
						}
					}
				}
				//Deleting all vertical beams in area to clean
				for(int b=0;b<bmAllVertical.length();b++){
					Beam bmTmp=bmAllVertical[b];
					Body bdBmTmp=bmTmp.envelopeBody();
					if(bdAllTimberscreated.hasIntersection(bdBmTmp)){//Beam is in contact with created beams, must be erased
						bmTmp.dbErase();
					}
				}
			}
		}
	}
	else{//No beam selected
		//Pocket's extreme points along vy THESE POINTS WILL SET THE AREA TO CLEAN
		Point3d ptCtTop=ptElTop; 
		Point3d ptCtBottom=ptElBottom;
		Point3d ptCtLeft, ptCtRight;			
		Point3d ptRef=_Pt0;
		//Relign ptRef to element center along vz
		ptRef+=vz*vz.dotProduct(ptElCen-ptRef);
		//Defining if wall needs to be modyfied
		if(vx.dotProduct(ptRef-ptElLeft)<0 || vx.dotProduct(ptElRight-ptRef)<0){//Reference point is NOT between left and right side of wall
				continue;//Jumps (e) to next wall
		}
		//Realign ptRef to element top
		ptRef+=vy*vy.dotProduct(ptElTop-ptRef);ptRef.vis();

		///////////////////////////////////////////////////////////////////////////OPENINGS////////////////////////////////////////////////////////////////////////////////////			
		int bOpeningFound=false;
		double dTotalSupport=nTimberQty*(dTW+dGap)-dGap;
		Point3d ptStartBdInt=ptRef;//Start point for intersecting body;
		ptStartBdInt+=vz*vz.dotProduct(csEl.ptOrg()-ptStartBdInt);//Realign to element origin
		double dBdIntH=abs(vy.dotProduct(ptStartBdInt-ptElBottom));//Intersecting body heigth
		double dBdIntTh=U(1000);//Intersecting body thickness
		dBdIntW=dTotalSupport;	
		Body bdPossibleInt(ptStartBdInt, vx,vy,vz,dBdIntW,dBdIntH,dBdIntTh,0,-1,0);bdPossibleInt.vis();
		Opening ops[]=el.opening();
		for(int op=0;op<ops.length();op++){
			double dToShrink=dTimbersAtSidesWidth*nNumberOfBeamsToSearchAtSides;				
			PlaneProfile ppOp(ops[op].plShape(ptElCen));
			ppOp.shrink(-dToShrink);
			PLine plRings[]=ppOp.allRings();
			PLine plOp=plRings[0];
			Body bdOp(plOp, vz*el.dBeamWidth(),0);bdOp.vis(3);
			if(bdOp.hasIntersection(bdPossibleInt)){
				bOpeningFound=true;
			}
		}
		///////////////////////////////////////////////////////////////////////////OPENINGS END ///////////////////////////////////////////////////////////////////////////			//Defining if beam intersects wall (Beams cuts wall)

		//Displaying
		if(e==0){//Only needed once
			double dRecSide=dTotalSupport;
			double dTh=U(5);
			PLine plDisplX(vy);
			plDisplX.addVertex(ptRef+vx*(dTotalSupport*.5+dTh)+vz*dWallWidth*.5);
			plDisplX.addVertex(ptRef-vx*(dTotalSupport*.5+dTh)+vz*dWallWidth*.5);
			plDisplX.addVertex(ptRef-vx*(dTotalSupport*.5+dTh)-vz*dWallWidth*.5);
			plDisplX.addVertex(ptRef+vx*(dTotalSupport*.5+dTh)-vz*dWallWidth*.5);
			plDisplX.close();
			dp.draw(plDisplX);
			plDisplX.vis(1);
			Map mpPL;
			mpPL.setPLine("plPointLoad", plDisplX);
			_Map.setMap("mpPL", mpPL);
			
			plDisplX.addVertex(ptRef+vx*(dTotalSupport*.5+dTh)-vz*dWallWidth*.5);
			plDisplX.addVertex(ptRef-vx*(dTotalSupport*.5+dTh)+vz*dWallWidth*.5);
			plDisplX.addVertex(ptRef+vx*(dTotalSupport*.5+dTh)+vz*dWallWidth*.5);
			plDisplX.addVertex(ptRef-vx*(dTotalSupport*.5+dTh)-vz*dWallWidth*.5);
			dp.draw(plDisplX);
			PLine plDispl(vz);
			plDispl.addVertex(ptRef-vx*(dTotalSupport*.5+dTh)-vy*dRecSide);
			plDispl.addVertex(ptRef-vx*(dTotalSupport*.5+dTh));
			plDispl.addVertex(ptRef+vx*(dTotalSupport*.5+dTh));
			plDispl.addVertex(ptRef+vx*(dTotalSupport*.5+dTh)-vy*dRecSide);
			plDispl.addVertex(ptRef+vx*(dTotalSupport*.5)-vy*dRecSide);
			plDispl.addVertex(ptRef+vx*(dTotalSupport*.5)-vy*dTh);
			plDispl.addVertex(ptRef-vx*(dTotalSupport*.5)-vy*dTh);
			plDispl.addVertex(ptRef-vx*(dTotalSupport*.5)-vy*(dRecSide));
			plDispl.close();
			plDispl.transformBy(vz*dWallWidth*.5);
			dp.draw(plDispl);
			plDispl.transformBy(-vz*dWallWidth);
			dp.draw(plDispl);
		}
		
		if(bOpeningFound){
			continue;//Jumps to next wall
		}
		
		//Create timbers
		Beam bmTimbersCreated[0];
		Point3d ptStart=ptRef-vx*dTotalSupport*.5;//Start point to insertions;
		ptStart+=vz*vz.dotProduct(csEl.ptOrg()-ptStart);//Realign to element origin
		double dTH=abs(vy.dotProduct(ptElBottom-ptStart));//Timber height
		double dTTh=el.dBeamWidth();//Timber thickness
		if (bCreate) {
			if(!bOpeningFound){
				for(int i; i<nTimberQty;i++){
					Beam bmTimber;
					bmTimber.dbCreate(ptStart, vy, vz, vx, dTH, dTTh, dTW, -1, -1, 1);
					bmTimber.setBeamCode(nTNumber);
					bmTimber.setColor(nBmColor);
					bmTimber.assignToElementGroup(el,TRUE,0,'E');
					bmTimbersCreated.append(bmTimber);
					ptStart+=vx*(dTW+dGap);
				}
			}
		}		
		ptCtLeft=ptRef-vx*dTotalSupport*.5;
		ptCtRight=ptRef+vx*dTotalSupport*.5;
				
		//VERTICAL BEAMS
		ptCtTop=ptElTop+vx*vx.dotProduct(ptRef-ptElTop);
		ptCtBottom=ptElBottom+vx*vx.dotProduct(ptRef-ptElBottom);
		BeamCut bmCtAll(ptCtTop+vz*dTolerance, vx, vy, vz, abs(vx.dotProduct(ptCtLeft-ptCtRight)) , abs(vy.dotProduct(ptCtTop-ptCtBottom)), el.dBeamWidth()+dTolerance*2, 0, -1, -1);
		if (bCreate) {
			for(int b=0; b<bmAllVertical.length(); b++){
				int bErase=true;
				Beam bmTmp=bmAllVertical[b];
				Body bdBm=bmTmp.envelopeBody();
				if(bmCtAll.cuttingBody().hasIntersection(bdBm)){
					for(int d=0; d<bmTimbersCreated.length(); d++){
						Beam bmTimber=bmTimbersCreated[d];
						if(bmTmp==bmTimber){
							bErase=false;
						}
					}
					if(bErase){
						bmTmp.dbErase();
					}
				}
			}
		}
		 
		//Splitting necessary beams on recalc
		Beam bmToSplit[0];
		if (bCreate) {
			//Searching beams which pocket will cut but also split
			for(int b=0; b<bmAllHorizontal.length(); b++){
				Beam bmTmp=bmAllHorizontal[b];
				//Horizontal points
				Point3d ptBmExtrX[]=bmTmp.envelopeBody().extremeVertices(vx);
				//Ordering points along vy	
				Line lnElOrgX(csEl.ptOrg(), vx);
				ptBmExtrX=lnElOrgX.projectPoints(ptBmExtrX);
				ptBmExtrX=lnElOrgX.orderPoints(ptBmExtrX);
				ptBmExtrX=(Line(bmTmp.ptCen(), bmTmp.vecX())).projectPoints(ptBmExtrX);
				Point3d ptBmLeft=ptBmExtrX[0];
				Point3d ptBmRight=ptBmExtrX[1];
				int bIsHalfLnd=bmTmp.subMap("BeamPocket").getInt("IAmHalfLandingPlate");
				if(vx.dotProduct(ptBmLeft-csEl.ptOrg())<vx.dotProduct(ptCtLeft-csEl.ptOrg()) && vx.dotProduct(ptCtRight-csEl.ptOrg()) < vx.dotProduct(ptBmRight-csEl.ptOrg())
					&& !bIsHalfLnd){ //Beam is not half landing support
						//bmToSplit.append(bmTmp);
				}
			}
			for(int b=0; b<bmToSplit.length(); b++){
				//Sorting split points along bm.vecX()
				Beam bmTmp=bmToSplit[b];
				Body bdBmTmp=bmTmp.realBody();
				Body bdToSubstract=bdBmTmp;
				bdToSubstract.intersectWith(bmCtAll.cuttingBody());
				Line lnBmVecX(bmTmp.ptCen(), bmTmp.vecX());
				Point3d ptBmExtX[]=bdToSubstract.extremeVertices(bmTmp.vecX());
				if(ptBmExtX.length()>1){
					ptBmExtX=lnBmVecX.orderPoints(ptBmExtX);
					Point3d ptTo=ptBmExtX[0];//ptTo.vis();
					Point3d ptFrom=ptBmExtX[1];//ptFrom.vis();
					bmTmp.dbSplit(ptFrom, ptTo);		
				}
			}
		}
	}
}












#End
#BeginThumbnail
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
M7?,/^6$1!8'GACT7D8/4C^[7,7^N7NH(8W=8H#UAA!53TZ]VY&>2<=L5G45Y
MM?%5*WQ/3L>3B<;5Q'QO3MT"BBBN<Y`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`DAGFMIEF@E>*5>CHQ4CMU%;B>+KT63PO;VSS,P(F*8Q@
M'G:/ESR,<8XY!S7/T549RC\+L7&I.'PNQ-=74][<R7-S(TDTARS-W_SZ5#11
M4D!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
H%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`'_V444
`





#End
