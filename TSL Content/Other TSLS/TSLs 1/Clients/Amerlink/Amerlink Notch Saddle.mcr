#Version 7
#BeginDescription
v1.5: 07-Mar-2007: Alberto Jena (aj@hsb-cad.com)
v1.4: 11-Jan-2007: David Rueda (dr@hsb-cad.com)
         - Name of tsl changed in order to mapping works properly. 
           Before name: Amerlink Double Round Saddle Notch
v1.3: 11-Jan-2007: David Rueda (dr@hsb-cad.com)
         - Labels added to logs
         - Problems on _bOnElementConstructed solved
         - Problems when re-opening drawing solved
v1.2: 08-Jan-2007: David Rueda (dr@hsb-cad.com)
         - reportNotice("\n "+T("No beam valid on log")+lgCoursesMale) 
                                 REPLACED BY 
           reportNotice("\n "+T("No beam valid on log ")+ i);
         - reportMessage("\n Wrong number of elelemts"); 
                                    CORRECTED: 	
           reportMessage("\n Wrong number of elements");
         - Creation of new beams improved
v1.1: 15-Dic-2006: David Rueda (dr@hsb-cad.com)
v1.0: 07-Dic-2006: David Rueda (dr@hsb-cad.com)

*************************************************************************
 COPYRIGHT
 ---------
 Copyright (C) 2006 by
 hsbSOFT N.V.
 ECUADOR

 The program may be used and/or copied only with the written
 permission from hsbSOFT N.V., or in accordance with
 the terms and conditions stipulated in the agreement/contract
 under which the program has been supplied.
 All rights reserved.
*************************************************************************


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 5
#KeyWords 
#BeginContents
Unit (1,"inch");

PropDouble dNeckH(0,U(7.6875),T("Beam's neck height"));
PropDouble dNeckW(1,U(4.25),T("Beam's neck width"));
PropDouble dDepth(2,U(4.125),T("Notch depth"));
PropDouble dNotchH(3,U(4.625),T("Notch height"));
PropDouble dBeamSide(4,U(1.5),T("New Beam side"));

if (_bOnInsert){
	showDialogOnce();
	_Element.append(getElement(T("Select male element Log")));
	_Element.append(getElement(T("Select female element Log")));
	
	Beam bmInterior,bmExterior, bmExteriorSide, bmExteriorFlp;
	
	bmInterior.dbCreate(_Pt0,_ZW,_XW,_YW);
	bmInterior.setColor(32);
	_Map.setEntity("bmInterior",bmInterior);
	
	bmExteriorSide.dbCreate(_Pt0,_ZW,_XW,_YW);
	bmExteriorSide.setColor(32);
	_Map.setEntity("bmExteriorSide",bmExteriorSide);
	
	bmExterior.dbCreate(_Pt0,_ZW,_XW,_YW);
	bmExterior.setColor(32);
	_Map.setEntity("bmExterior",bmExterior);

	bmExteriorFlp.dbCreate(_Pt0,_ZW,_XW,_YW);
	bmExteriorFlp.setColor(32);
	_Map.setEntity("bmExteriorFlp",bmExteriorFlp);
	
	return;
}

if(_bOnElementConstructed){
	
	//Deleting created beams from database
	if(_Map.hasEntity("bmInterior")){
		Entity ent = _Map.getEntity("bmInterior");
		ent.dbErase(); 
	}
	if(_Map.hasEntity("bmExteriorSide")){
		Entity ent = _Map.getEntity("bmExteriorSide");
		ent.dbErase(); 
	}
	if(_Map.hasEntity("bmExterior")){
		Entity ent = _Map.getEntity("bmExterior");
		ent.dbErase(); 
	}
	if(_Map.hasEntity("bmExteriorFlp")){
		Entity ent = _Map.getEntity("bmExteriorFlp");
		ent.dbErase(); 
	}

	//Erasing map
	_Map=Map();
	
	//Creating beams
	Beam bmInterior,bmExterior, bmExteriorSide, bmExteriorFlp;
	bmInterior.dbCreate(_Pt0,_ZW,_XW,_YW);
	bmInterior.setColor(32);
	_Map.setEntity("bmInterior",bmInterior);
	
	bmExteriorSide.dbCreate(_Pt0,_ZW,_XW,_YW);
	bmExteriorSide.setColor(32);
	_Map.setEntity("bmExteriorSide",bmExteriorSide);
	
	bmExterior.dbCreate(_Pt0,_ZW,_XW,_YW);
	bmExterior.setColor(32);
	_Map.setEntity("bmExterior",bmExterior);

	bmExteriorFlp.dbCreate(_Pt0,_ZW,_XW,_YW);
	bmExteriorFlp.setColor(32);
	_Map.setEntity("bmExteriorFlp",bmExteriorFlp);
	
}

_ThisInst.assignToElementGroup(_Element0,false);
_ThisInst.assignToElementGroup(_Element1,false);
setDependencyOnEntity(_Element[0]);
setDependencyOnEntity(_Element[1]);

if(_Element.length()!=2){
	reportMessage("\n"+T(" Wrong number of elelemts"));
	eraseInstance();
	return;
}

ElementLog elLogMale=(ElementLog) _Element[0];
ElementLog elLogFemale=(ElementLog) _Element[1];
if (!elLogMale.bIsValid() || !elLogFemale.bIsValid()){
	reportMessage("\n "+T("No valid elements"));
	eraseInstance();
	return;
}

//element width
double dElMaleW=abs(elLogMale.dPosZOutlineBack());
double dElFemaleW=abs(elLogFemale.dPosZOutlineBack());

//Get the log courses from the ElementLog
LogCourse lgCoursesMale[] = elLogMale.logCourses();
LogCourse lgCoursesFemale[] = elLogFemale.logCourses();

//if (lgCoursesMale.length()!=lgCoursesFemale.length()){
//	reportMessage("\n "+T("The two walls need to have the same courses"));
//	return;																					
//}

Line lnMaleFront (elLogMale.ptOrg(), elLogMale.vecX());
Line lnMaleBack (elLogMale.ptOrg()-elLogMale.vecZ()*dElMaleW, elLogMale.vecX());
Point3d ptInterior;
Point3d ptExterior;
Point3d ptExteriorSide;
Point3d ptExteriorSideFlp;

//Outline Walls os the elements
PLine plFemale= elLogFemale.plOutlineWall();
PLine plMale= elLogMale.plOutlineWall();
	
//Extreme Vertex
Point3d ptVerFem[]=plFemale.vertexPoints(TRUE);
Point3d ptVerMa[]=plMale.vertexPoints(TRUE);

Point3d ptCenMale;
ptCenMale.setToAverage(ptVerMa);
//ptCenMale.vis(1);

Point3d ptCenFem;
ptCenFem.setToAverage(ptVerFem);
//ptCenFem.vis(2);
	
Point3d ptInt[] = plFemale.intersectPoints(lnMaleFront);
Point3d ptExt[] = plFemale.intersectPoints(lnMaleBack);

if (ptInt.length()<2 || ptExt.length()<2){
	reportMessage("\n "+T("The walls are parallel"));
	return;
}

if (abs(elLogFemale.vecX().dotProduct(ptInt[0]-ptCenFem))>abs(elLogFemale.vecX().dotProduct(ptExt[0]-ptCenFem))){
		ptInt = plFemale.intersectPoints(lnMaleBack);
		ptExt = plFemale.intersectPoints(lnMaleFront);
}

ptInterior=ptInt[0];
ptExteriorSideFlp=ptInt[1];
if (abs(elLogMale.vecX().dotProduct(ptInt[0]-ptCenMale))>abs(elLogMale.vecX().dotProduct(ptInt[1]-ptCenMale))){
	ptInterior=ptInt[1];
	ptExteriorSideFlp=ptInt[0];
}
	
ptExterior=ptExt[1];
ptExteriorSide=ptExt[0];
if (abs(elLogMale.vecX().dotProduct(ptExt[0]-ptCenMale))>abs(elLogMale.vecX().dotProduct(ptExt[1]-ptCenMale))){
	ptExterior=ptExt[0];
	ptExteriorSide=ptExt[1];
}

Vector3d vecXMale=elLogMale.vecX();
Vector3d vecXFemale=elLogFemale.vecX();
if (vecXMale.dotProduct(ptInterior-ptCenMale)<0)
	vecXMale=-vecXMale;
if (vecXFemale.dotProduct(ptInterior-ptCenFem)<0)
	vecXFemale=-vecXFemale;
	
if(!vecXFemale.isPerpendicularTo(vecXMale)){ 
	reportMessage("\n "+T("Walls must be perpendicular"));
	return;
}

Point3d ptExtremesMale[] = elLogMale.plEnvelope(ptCenMale).vertexPoints(TRUE);
Point3d ptExtremesFemale[] = elLogFemale.plEnvelope(ptCenFem).vertexPoints(TRUE);
double dHeight=0;//Height of all logwall
double dHeightMale=0;//Height of all logwall
double dHeightFemale=0;//Height of all logwall

for (int i=0; i<ptExtremesMale.length(); i++){
	if (abs(elLogMale.vecY().dotProduct(ptInterior-ptExtremesMale[i]))>dHeightMale)	{
		dHeightMale=abs(elLogMale.vecY().dotProduct(ptInterior-ptExtremesMale[i]));
	}
}
for (int i=0; i<ptExtremesFemale.length(); i++){
	if (abs(elLogFemale.vecY().dotProduct(ptInterior-ptExtremesFemale[i]))>dHeightFemale)	{
		dHeightFemale=abs(elLogFemale.vecY().dotProduct(ptInterior-ptExtremesFemale[i]));
	}
}

if (dHeightMale>=dHeightFemale)
	dHeight=dHeightFemale;
else
	dHeight=dHeightMale;


//Finding START POINT
LineSeg ls(ptInterior, ptExterior);
Point3d ptDraw = ls.ptMid();//THIS IS THE STARTING POINT FOR ALL THE CUTS (EXCEPT THOSE FOR THE EXTRA BEAMS)
_Pt0=ptDraw;

//Get beam heights
Beam bmMaleAll[]=elLogMale.beam();
bmMaleAll=_ZW.filterBeamsPerpendicular(bmMaleAll);
Beam bmFemaleAll[]=elLogFemale.beam();
bmFemaleAll=_ZW.filterBeamsPerpendicular(bmFemaleAll);

if(bmMaleAll.length()==0||bmFemaleAll.length()==0){
	reportMessage("\n "+T("Any of the wall has not beams or wrong beams definition"));
	return;
}

//Getting HEIGHT of beams (height is the most HORIZONTAL size of beam)
double dMaleBeamHeight=bmMaleAll[0].dD(vecXFemale);
double dFemaleBeamHeight=bmFemaleAll[0].dD(vecXMale);
//Getting WIDTH of beams (width is the most VERTICAL size of beam)
double dMaleBeamWidth=bmMaleAll[0].dD(_ZW);
double dFemaleBeamWidth=bmFemaleAll[0].dD(_ZW);

//Create lateral cuts: NECK CUTS
BeamCut bmctMaleLateral1(ptDraw+vecXFemale*dNeckW*.5,vecXMale,_ZW,vecXFemale,dNeckH,dHeight,dMaleBeamHeight*.5,0,1,1);
BeamCut bmctMaleLateral2(ptDraw-vecXFemale*dNeckW*.5,vecXMale,_ZW,vecXFemale,dNeckH,dHeight,dMaleBeamHeight*.5,0,1,-1);
BeamCut bmctFemaleLateral1(ptDraw+vecXMale*dNeckW*.5,vecXMale,_ZW,vecXFemale,dFemaleBeamHeight*.5,dHeight,dNeckH,1,1,0);
BeamCut bmctFemaleLateral2(ptDraw-vecXMale*dNeckW*.5,vecXMale,_ZW,vecXFemale,dFemaleBeamHeight*.5,dHeight,dNeckH,-1,1,0);

bmctMaleLateral1.addMeToGenBeamsIntersect(bmMaleAll);
bmctMaleLateral2.addMeToGenBeamsIntersect(bmMaleAll);
bmctFemaleLateral1.addMeToGenBeamsIntersect(bmFemaleAll);
bmctFemaleLateral2.addMeToGenBeamsIntersect(bmFemaleAll); 

Body bdValid (ptInterior, vecXMale, elLogMale.vecY(), vecXFemale, U(5), U(200), U(5), 0, 1, 0);
//bdValid.vis();

//Create 4 extra vertical beams
double dDistToRealign=(dNotchH-dNeckW)*.5;
double dDistAvailable=(dNeckH-dNotchH)*.5+dDistToRealign;

//Checking if beam will fit in its place
if(dBeamSide<=0||dBeamSide>dDistAvailable){
	reportNotice("\n"+T("Size for new beams cannot be used here"));
	return;
}

//Find insertion points
Point3d ptBmInterior, ptBmExterior,ptBmExteriorSide,ptBmExteriorFlp;
ptBmInterior=ptBmExterior=ptBmExteriorSide=ptBmExteriorFlp=ptDraw;

ptBmInterior+=-vecXMale*(dNotchH*.5-dDistToRealign+dDistAvailable*.5)-vecXFemale*(dNeckW*.5+dDistAvailable*.5);
ptBmExteriorSide+=-vecXMale*(+dNotchH*.5-dDistToRealign+dDistAvailable*.5)+vecXFemale*(dNeckW*.5+dDistAvailable*.5);
ptBmExterior+=vecXMale*(dNotchH*.5-dDistToRealign+dDistAvailable*.5)+vecXFemale*(dNeckW*.5+dDistAvailable*.5);
ptBmExteriorFlp+=vecXMale*(dNotchH*.5-dDistToRealign+dDistAvailable*.5)+vecXFemale*-(dNeckW*.5+dDistAvailable*.5);
 
Beam bmInterior,bmExterior, bmExteriorSide, bmExteriorFlp;
Cut ctBtm(ptDraw,-_ZW);
Cut ctTop(ptDraw+_ZW*dHeight,_ZW);

if(_Map.hasEntity("bmInterior")){
	Entity ent = _Map.getEntity("bmInterior");
	Beam bmInterior=(Beam)ent;
	if(!bmInterior.bIsValid()){
		reportNotice("\n"+T("Error on beam creation"));
		return;
	}
	bmInterior.transformBy(ptBmInterior-bmInterior.ptCen()+_ZW*bmInterior.solidLength()*.5);
	bmInterior.setD(vecXMale,dBeamSide);
	bmInterior.setD(vecXFemale,dBeamSide);
	bmInterior.addToolStatic(ctBtm,true);
	bmInterior.addToolStatic(ctTop,true);
	bmInterior.assignToElementGroup(_Element0,false);
	bmInterior.assignToElementGroup(_Element1,false);
}
else{
	reportNotice("\n"+T("Error on beam creation"));
}
if(_Map.hasEntity("bmExterior")){
	Entity ent = _Map.getEntity("bmExterior");
	Beam bmExterior=(Beam)ent;
	if(!bmExterior.bIsValid()){
		reportNotice("\n"+T("Error on beam creation"));
		return;
	}	
	bmExterior.transformBy(ptBmExterior-bmExterior.ptCen()+_ZW*bmExterior.solidLength()*.5);
	bmExterior.setD(vecXMale,dBeamSide);
	bmExterior.setD(vecXFemale,dBeamSide);
	bmExterior.addToolStatic(ctBtm,true);
	bmExterior.addToolStatic(ctTop,true);
	bmExterior.assignToElementGroup(_Element0,false);
	bmExterior.assignToElementGroup(_Element1,false);
	
}
else{
	reportNotice("\n"+T("Error on beam creation"));
}
if(_Map.hasEntity("bmExteriorSide")){
	Entity ent = _Map.getEntity("bmExteriorSide");
	Beam bmExteriorSide=(Beam)ent;
	if(!bmExteriorSide.bIsValid()){
		reportNotice("\n"+T("Error on beam creation"));
		return;
	}	
	bmExteriorSide.transformBy(ptBmExteriorSide-bmExteriorSide.ptCen()+_ZW*bmExteriorSide.solidLength()*.5);
	bmExteriorSide.setD(vecXMale,dBeamSide);
	bmExteriorSide.setD(vecXFemale,dBeamSide);
	bmExteriorSide.addToolStatic(ctBtm,true);
	bmExteriorSide.addToolStatic(ctTop,true);
 	bmExteriorSide.assignToElementGroup(_Element0,false);
	bmExteriorSide.assignToElementGroup(_Element1,false);
}
else{
	reportNotice("\n"+T("Error on beam creation"));
}
if(_Map.hasEntity("bmExteriorFlp")){
	Entity ent = _Map.getEntity("bmExteriorFlp");
	Beam bmExteriorFlp=(Beam)ent;
	if(!bmExteriorFlp.bIsValid()){
		reportNotice("\n"+T("Error on beam creation"));
		return;
	}	
	bmExteriorFlp.transformBy(ptBmExteriorFlp-bmExteriorFlp.ptCen()+_ZW*bmExteriorFlp.solidLength()*.5);
	bmExteriorFlp.setD(vecXMale,dBeamSide);
	bmExteriorFlp.setD(vecXFemale,dBeamSide);
	bmExteriorFlp.addToolStatic(ctBtm,true);
	bmExteriorFlp.addToolStatic(ctTop,true);
	bmExteriorFlp.assignToElementGroup(_Element0,false);
	bmExteriorFlp.assignToElementGroup(_Element1,false);
}
else{
	reportNotice("\n"+T("Error on beam creation"));
}
//EXTRA BEAMS CREATED

 
int nMaleCourse=lgCoursesMale.length();
int nFemaleCourse=lgCoursesFemale.length();

int nCourses=nMaleCourse;
if (nFemaleCourse<nMaleCourse)
	nCourses=nFemaleCourse;

//Adding notch cuts
for (int i=0; i<nCourses; i++){
	Beam bmLgCMale[]=lgCoursesMale[i].beam();
	bmLgCMale= _ZW.filterBeamsPerpendicular(bmLgCMale);
	Beam bmMale[0];
	for (int x=0; x<bmLgCMale.length(); x++)
		if (bmLgCMale[x].envelopeBody(TRUE, TRUE).hasIntersection(bdValid))
			bmMale.append(bmLgCMale[x]);
				
	Beam bmLgCFemale[]=lgCoursesFemale[i].beam();
	bmLgCFemale= _ZW.filterBeamsPerpendicular(bmLgCFemale);
	Beam bmFemale[0];
	for (int x=0; x<bmLgCFemale.length(); x++){
		if (bmLgCFemale[x].envelopeBody(TRUE, TRUE).hasIntersection(bdValid))
			bmFemale.append(bmLgCFemale[x]);
	}
	
	if (bmFemale.length()==0 || bmMale.length()==0){
		reportNotice("\n "+T("No beam valid on log ")+ i);
	}
	else{
		
		//Getting highest point of beam
		Point3d ptBeamVerticalExtreme[]=bmMale[0].envelopeBody().extremeVertices(_ZW);
		Point3d ptBeamHighest=ptBeamVerticalExtreme[ptBeamVerticalExtreme.length()-1]+_ZW*elLogMale.dTongue();
		
		double dDefaultValue=U(8);
		
		//Find start point for every logcourse
		Point3d ptMiddleCut =ptDraw+_ZW*(_ZW.dotProduct(ptBeamHighest-ptDraw)-dDepth);

		//Cut in male beam
		BeamCut bmctMaleCenter(ptMiddleCut,vecXMale,_ZW,vecXFemale, dNotchH, dDefaultValue, dDefaultValue,0,1,0);
		bmctMaleCenter.addMeToGenBeamsIntersect(bmMale);
	
		//Cuts in female beam
		//Main cut
		BeamCut bmctFemaleCenter(ptMiddleCut,vecXMale,_ZW,vecXFemale, dDefaultValue, dDefaultValue, dNeckW,0,-1,0);
		bmctFemaleCenter.addMeToGenBeamsIntersect(bmFemale);
		//Tongue cut
		Point3d ptFemaleAllExtremes[]=bmFemale[0].envelopeBody().extremeVertices(_ZW);
		Point3d ptTongueBottom=ptFemaleAllExtremes[ptFemaleAllExtremes.length()-1];
		Point3d ptTongueCut=ptMiddleCut;
		ptTongueCut+=_ZW*_ZW.dotProduct(ptTongueBottom-ptTongueCut);
		BeamCut bmctFemaleTonge(ptTongueCut,vecXMale,_ZW,vecXFemale,bmFemale[0].dD(vecXMale)*1.5,elLogFemale.dTongue()*2,dNeckW,0,1,0);
		bmctFemaleTonge.addMeToGenBeams(bmFemale);
		
		//Setting key on map for labeling
		String sLR, sNotchKey, sBmKey;
		
		//Finding side
		//Male wall
		if(elLogMale.vecX().dotProduct(ptDraw-ptCenMale)>0){//Notch is at rigth side
			sLR="R";
			sNotchKey="NOTCH_2";
		}
		else{
			sLR="L";
			sNotchKey="NOTCH_1";
		}
		sBmKey="B"+sLR;
		
		Map mapMale= bmMale[0].subMap("AMERLINK");
		mapMale.setString(sNotchKey, sBmKey);
		bmMale[0].setSubMap("AMERLINK", mapMale);
		
		//Female wall
		sLR=sNotchKey=sBmKey="";
		if(elLogFemale.vecX().dotProduct(ptDraw-ptCenFem)>0){//Notch is at rigth side
			sLR="R";
			sNotchKey="NOTCH_2";
		}
		else{
			sLR="L";
			sNotchKey="NOTCH_1";
		}
		sBmKey="T"+sLR;
		
		Map mapFemale= bmFemale[0].subMap("AMERLINK");
		mapFemale.setString(sNotchKey, sBmKey);
		bmFemale[0].setSubMap("AMERLINK", mapFemale);
	
		
	}
}

//Display 
double dSize = U(1);
Display dspl (-1);
PLine pl1(_ZW);
PLine pl2(_ZW);
pl1.addVertex(ptDraw+elLogFemale.vecX()*dSize);
pl1.addVertex(ptDraw-elLogFemale.vecX()*dSize);
pl2.addVertex(ptDraw-elLogMale.vecX()*dSize);
pl2.addVertex(ptDraw+elLogMale.vecX()*dSize);
dspl.draw(pl1);
dspl.draw(pl2);





#End
#BeginThumbnail



#End
