#Version 7
#BeginDescription
v1.2: 11-Jan-2007: David Rueda (dr@hsb-cad.com)
         - Name of tsl changed in order to mapping works properly. 
           Before name: Amerlink Double Round Saddle Notch Classic
v1.1: 11-Jan-2007: David Rueda (dr@hsb-cad.com)
         - Labels added to logs
         - Creation of extra beam improved
v1.0: 26-Dic-2006: David Rueda (dr@hsb-cad.com)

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
#MinorVersion 2
#KeyWords 
#BeginContents
Unit (1,"inch");

PropDouble dNeckH(0,U(5.59375),T("Beam's neck height"));
PropDouble dNeckD(1,U(1.5),T("Beam's neck depth"));
PropDouble dDepth(2,U(4.125),T("Notch depth"));
PropDouble dNotchH(3,U(4.0625),T("Notch height"));
PropDouble dBeamSide(4,U(1.5),T("New Beam side"));

if (_bOnInsert){
	showDialogOnce();
	_Element.append(getElement(T("Select male element Log")));
	_Element.append(getElement(T("Select female element Log")));
	
	//Creating beam
	Beam bmExterior;
	bmExterior.dbCreate(_Pt0,_ZW,_XW,_YW);
	bmExterior.setColor(32);
	_Map.setEntity("bmExterior",bmExterior);	
	
	return;
}

if(_Element.length()!=2){
	reportMessage("\n Wrong number of elelemts");
	eraseInstance();
	return;
}

if(_bOnElementConstructed){
	
	//Deleting created beam from database
	if(_Map.hasEntity("bmExterior")){
		Entity ent = _Map.getEntity("bmExterior");
		ent.dbErase();
	}
	
	//Erasing map
	_Map = Map();

	//Creating beam
	Beam bmExterior;
	bmExterior.dbCreate(_Pt0,_ZW,_XW,_YW);
	bmExterior.setColor(32);
	_Map.setEntity("bmExterior",bmExterior);	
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

if (lgCoursesMale.length()!=lgCoursesFemale.length()){
	reportMessage("\n "+T("The two walls need to have the same courses"));
	return;
}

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

Point3d ptCenFem;
ptCenFem.setToAverage(ptVerFem);
//ptCenFem.vis(2);
	
Point3d ptCenMale;
ptCenMale.setToAverage(ptVerMa);
//ptCenMale.vis(1);
	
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

Point3d ptExtremes[] = elLogMale.plEnvelope(ptCenMale).vertexPoints(TRUE);
double dHeight=0;//Height of all logwall
for (int i=0; i<ptExtremes.length(); i++){
	if (abs(elLogMale.vecY().dotProduct(ptInterior-ptExtremes[i]))>dHeight)	{
		dHeight=abs(elLogMale.vecY().dotProduct(ptInterior-ptExtremes[i]));
	}
}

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
Point3d ptMaleCut, ptFemaleCut;
ptMaleCut=ptFemaleCut=ptDraw;
ptMaleCut+=vecXFemale*dMaleBeamHeight*.5;
ptFemaleCut+=vecXMale*dFemaleBeamHeight*.5;

BeamCut bmctMaleLateral1(ptMaleCut,vecXMale,_ZW,vecXFemale,dNeckH,dHeight,dNeckD,0,1,-1);
BeamCut bmctFemaleLateral1(ptFemaleCut,vecXMale,_ZW,vecXFemale,dNeckD,dHeight,dNeckH,-1,1,0);


bmctMaleLateral1.addMeToGenBeamsIntersect(bmMaleAll);
bmctFemaleLateral1.addMeToGenBeamsIntersect(bmFemaleAll);

Body bdValid (ptInterior, vecXMale, elLogMale.vecY(), vecXFemale, U(5), U(200), U(5), 0, 1, 0);
//bdValid.vis();


//Create extra vertical beam
double dDistAvailable=dNeckD+(dNeckH-dMaleBeamHeight)*.5;

//Checking if beam will fit in its place
if(dBeamSide<=0||dBeamSide>dDistAvailable){
	reportNotice("\n"+T("Size for new beams cannot be used here"));
	return;
}
 
//Find insertion points
Point3d ptBmExterior=ptDraw;
ptBmExterior+=vecXMale*(dNeckH*.5-dDistAvailable*.5)+vecXFemale*(dNeckH*.5-dDistAvailable*.5);

Beam bmExterior;
Cut ctBtm(ptDraw,-_ZW);
Cut ctTop(ptDraw+_ZW*dHeight,_ZW);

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
//EXTRA BEAM CREATED

//Adding notch cuts to every log course
for (int i=0; i<lgCoursesMale.length(); i++){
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
		reportNotice("\n "+T("No beam valid on log")+lgCoursesMale);
	}
	else{
		
		//Getting highest point of beam
		Point3d ptBeamVerticalExtreme[]=bmMale[0].envelopeBody().extremeVertices(_ZW);
		Point3d ptBeamHighest=ptBeamVerticalExtreme[ptBeamVerticalExtreme.length()-1]+_ZW*elLogMale.dTongue();
		
		double dDefaultValue=U(8);
		
		//Find start point for every logcourse
		Point3d ptMiddleCut =ptDraw+_ZW*(_ZW.dotProduct(ptBeamHighest-ptDraw)-dDepth);

		//Cut in male beam
		ptMaleCut=ptMiddleCut-vecXMale*dNeckH*.5;
		BeamCut bmctMaleCenter(ptMaleCut,vecXMale,_ZW,vecXFemale, dNotchH, dDefaultValue, dDefaultValue,1,1,0);
		bmctMaleCenter.addMeToGenBeamsIntersect(bmMale); 
	
		//Cuts in female beam
		double dCutAreaInFemale=dMaleBeamHeight-dNeckD;
		ptFemaleCut=ptMiddleCut-vecXMale*dNeckH*.5-vecXFemale*(dMaleBeamHeight*.5-dCutAreaInFemale);
		//Main cut
		BeamCut bmctFemaleCenter(ptFemaleCut,vecXMale,_ZW,vecXFemale, dNotchH, dDefaultValue, dCutAreaInFemale,1,-1,-1);
		bmctFemaleCenter.addMeToGenBeamsIntersect(bmFemale);
 		//Tongue cut
		Point3d ptFemaleAllExtremes[]=bmFemale[0].envelopeBody().extremeVertices(_ZW);
		Point3d ptTongueBottom=ptFemaleAllExtremes[ptFemaleAllExtremes.length()-1];
		Point3d ptTongueCut=ptMiddleCut;
		ptTongueCut+=_ZW*_ZW.dotProduct(ptTongueBottom-ptTongueCut);
		BeamCut bmctFemaleTonge(ptTongueCut,vecXMale,_ZW,vecXFemale,bmFemale[0].dD(vecXMale)*1.5,elLogFemale.dTongue()*2,dNeckH,0,1,0);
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
