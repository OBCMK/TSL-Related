#Version 8
#BeginDescription
Version 2.7  15.03.2010   th@hsbCAD.de
EN bugFix
DE bugFix Toleranzen
Version 2.6  19.01.2007   th@hsbCAD.de
EN bugFix
DE bugFix bei kleinen Fräserdurchmessern
Version 2.5  10.01.2007   th@hsbCAD.de
EN   new option to clean inner profile milling on female beam
   - contour is now offseted on the female edge (20mm)
DE   neue Option 'Bearbeitung freiräumen' fräst auch innerhalb der Kontur
   - Konturfräsung um 200mm nach außen versetzt um Einstichabrundung
     zu vermeiden
Version 2.4   12.10.2006   th@hsbCAD.de
EN   freeprofile tool added to female beam
DE   Werkzeug freies Profil zu durchlaufendem Stab ergänzt
Version 2.31 24.08.2006   dr@hsb-cad.com
Version 2.3   16.08.2006   dr@hsb-cad.com
Version 2.2   28.07.2006   dr@hsb-cad.com
Version 2.0   29.06.2006   dr@hsb-cad.com
Version 1.0   13.06.2006   dr@hsb-cad.com
DE erzeugt eine klassische T-Verbindung eines Tiroler Fachwerks
EN creates a classical T-connection of a tyrolean post and beam construction













#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 7
#KeyWords 
#BeginContents
//v2.0: 29-Jun-06: (DR)
//v1.0: 13-Jun-06: (DR)

U(1,"mm");

PropDouble dMidOff(0,U(0),T("|Offset from mid|"));
PropDouble dDepth(1,U(10),T("|Depth|"));
PropDouble dHead(2,U(50),T("|Head width|"));
PropDouble dFemaleDepth(3,U(40),T("|Depth in female beam|"));
String arSYesNo[] = {T("No"), T("Yes")};
int arNYesNo[]  = {_kNo, _kYes};
PropString sFlip(0, arSYesNo, T("|Flip|"));
int nFlip = arNYesNo[ arSYesNo.find(sFlip,0) ];
PropInt nPegQty(0, 3, T("|Peg Qty.|"));
PropDouble dPSp(4, U(10), T("|Peg spacing|"));
PropDouble dPegDiam(5, U(25), T("|Peg diameter|"));
PropDouble dMaleXOff(6,0,T("|Offset in male X axis|"));
PropDouble dFemaleXOff(7,0,T("|Offset in female X axis|"));
PropString sDrillMale(2, arSYesNo, T("|Drill in male beam|"),1);
PropString sCleanInside(3, arSYesNo, T("|Clean female milling|"));
int nDrillMale = arNYesNo[ arSYesNo.find(sDrillMale,1) ];


	
if (_bOnInsert) 
{	

	_Beam.append(getBeam(T("|Select male beam|")));	
	_Beam.append(getBeam(T("|Select female beam|")));	
	showDialogOnce();
	return;
}

if(_Beam.length()!=2){
	eraseInstance();
	return
}

Display dspl (-1);

if(_kNameLastChangedProp==T("|Peg Qty.|"))         
{
	if(nPegQty==0){
		dPSp.setReadOnly(true);
		dPegDiam.setReadOnly(true);
		dMaleXOff.setReadOnly(true);
		dFemaleXOff.setReadOnly(true);
		sDrillMale.setReadOnly(true);
	}
	else{
		dPSp.setReadOnly(false);
		dPegDiam.setReadOnly(false);
		dMaleXOff.setReadOnly(false);
		dFemaleXOff.setReadOnly(false);
		sDrillMale.setReadOnly(false);	
		if(dPegDiam==0)
			dPegDiam.set(U(20));
		if(dPSp==0)
			dPSp.set(U(5));
		}
}

//Checking if beams has common body
Body bd1=_Beam0.envelopeBody();
Body bd2=_Beam1.envelopeBody();
if(!bd1.hasIntersection(bd2)){
	reportNotice(T("\n"+T("|Insertion is not possible|")));
	eraseInstance();
	return
}	

//Getting some reference points and vectors
Body bdInt=_Beam0.realBody();
bdInt.intersectWith(_Beam1.realBody());//Common body between male and female beams
Vector3d vecCutOut=_X1;//Pointing "Down" along female's X axis
Vector3d vecMaleX=_X0;//Pointing to _Pt0
if(_X0.dotProduct(_X1)>0){
	vecCutOut=-vecCutOut;//Assuring points down 
}
Vector3d vecMaleY=_Beam0.vecD(_Z1);
Vector3d vecMaleZ=vecMaleY.crossProduct(_Z1);
vecMaleZ.normalize();
if(nFlip==1){
	vecMaleZ=-vecMaleZ;
}

Vector3d vecFemaleX = _X1;
if (vecFemaleX.dotProduct(_X0) < 0)
	vecFemaleX= -vecFemaleX;

//Checking if male beam will be modyfied
Point3d ptMaleFace=_Beam0.ptCen()+vecMaleZ*_Beam0.dD(vecMaleZ)*.5;
Point3d ptFemaleFace=_Beam1.ptCen()+vecMaleZ*(_Beam1.dD(vecMaleZ)*.5-dFemaleDepth);
ptMaleFace.vis(1);
ptFemaleFace.vis(2);
vecMaleZ.vis(ptMaleFace,3);
if(vecMaleZ.dotProduct(ptMaleFace-ptFemaleFace)<0){//Beams arenot well aligned (must flip)
	vecMaleZ=-vecMaleZ;//Auto flip to see if works
		if(vecMaleZ.dotProduct(ptMaleFace-ptFemaleFace)<0){//Beams arenot well aligned (must flip)
			reportNotice(T("\n"+T("|Insertion is not possible|")));
			eraseInstance();
			return
		}
}

ptMaleFace.vis();ptFemaleFace.vis();vecMaleZ.vis(ptMaleFace);
	
//Male beam cuts
//Cutting in midpoint of female beam
Point3d ptMidCut=_Beam1.ptCen()-_Z1*dMidOff;
Cut ctMid (ptMidCut,_Z1);
_Beam0.addTool(ctMid,true);

//Head cut
double dAng=acos(_X0.dotProduct(_X1));
if(dAng>90){
	dAng=180-dAng;
}
Vector3d vecSideMale=_Beam0.vecD(-_Z1);
Plane plnMaleSide(_Beam0.ptCen()+vecSideMale*_Beam0.dD(vecSideMale)*.5,vecSideMale);
Line lnMidCut(ptMidCut,vecCutOut);
Point3d ptHead=lnMidCut.intersect(plnMaleSide,0);
double dDistToCut=dHead/tan(dAng);
Point3d ptHeadCut=ptHead-vecMaleX*dDistToCut;
Cut ctHead(ptHeadCut,vecMaleX);
_Beam0.addTool(ctHead);

//Lateral cut
Plane plnLateral(_Beam1.ptCen()-_Z1*_Beam1.dD(_Z1)*.5,_Z1);
Line lnLateral(_Beam0.ptCen()+vecMaleY*_Beam0.dD(vecMaleY)*.5,_X0);
Point3d ptLateral=lnLateral.intersect(plnLateral,0);
BeamCut bctLateral1 (ptLateral,-vecCutOut,_Z1,-vecCutOut.crossProduct(_Z1),dDepth/sin(dAng),U(300),_Beam0.dD(_Y1)*2,1,1,0);
_Beam0.addTool(bctLateral1);
ptLateral+=-vecCutOut*dDepth/sin(dAng);


Plane plnMidCut(ptMidCut,_Z1);
Point3d ptDeepCut=lnLateral.intersect(plnMidCut,0);
Vector3d vec1=ptDeepCut-ptLateral;vec1.normalize();
Vector3d vec2=vec1.rotateBy(90, vecMaleZ);
if(vec2.dotProduct(vecCutOut)<0)//Assuring always points "down", to have an ortogonal vectors sistem
	vec2=-vec2;						
Vector3d vec3=vec1.crossProduct(vec2);
BeamCut bctLateral2 (ptLateral,vec1,vec2,vec3,U(1000),dDepth*2,_Beam0.dD(_Y1)*2,1,1,0);
_Beam0.addTool(bctLateral2);

ptLateral+=vecMaleZ*(vecMaleZ.dotProduct(_Beam1.ptCen()-ptLateral)+_Beam1.dD(vecMaleZ)*.5);//Realigning with upper face of female beam
ptLateral+=-vecMaleZ*dFemaleDepth;//Moving depth in female beam
BeamCut bctLateral3 (ptLateral,-vecCutOut,-vecMaleZ,-_Z1,U(1000),U(1000),U(1000),1,1,-1);
_Beam0.addTool(bctLateral3);


//Female beam cuts
//Getting vertex of the poligon to cut out 
ptHeadCut+=vecMaleZ*vecMaleZ.dotProduct((_Beam1.ptCen()+vecMaleZ*_Beam1.dD(vecMaleZ)*.5)-ptHeadCut);//Aligning to face to trace ParHouse
Point3d ptVertex1=ptHeadCut;
Plane plnHead(ptHeadCut,vecMaleX);
Point3d ptVertex2=lnMidCut.intersect(plnHead,0);
Point3d ptVertex3=ptDeepCut;
ptDeepCut+=vecMaleZ*vecMaleZ.dotProduct(ptVertex1-ptDeepCut);
Plane plnMaleInLateral(ptLateral,vecMaleY);
//Point3d ptVertex3=lnMidCut.intersect(plnMaleInLateral,0);
Point3d ptVertex4=ptLateral;
Line lnFemaleLateral(ptVertex4,vecCutOut);
Point3d ptVertex5=lnFemaleLateral.intersect(plnMaleSide,0);
//Realign these points in set depth along vecMaleZ
ptVertex2+=vecMaleZ*vecMaleZ.dotProduct(ptVertex1-ptVertex2);
ptVertex3+=vecMaleZ*vecMaleZ.dotProduct(ptVertex1-ptVertex3);
ptVertex4+=vecMaleZ*vecMaleZ.dotProduct(ptVertex1-ptVertex4);
ptVertex5+=vecMaleZ*vecMaleZ.dotProduct(ptVertex1-ptVertex5);
//ptVertex1.vis(2);ptVertex2.vis();ptVertex3.vis();ptVertex4.vis();ptVertex5.vis();

//Cutting
// th 19.01.2007
// commenetd out due to tool problems on K2
/*if(dHead!=0){
	Vector3d vecH0X=-vecMaleX;
	Vector3d vecH0Y=vecMaleY;
	Vector3d vecH0Z=-vecMaleZ;		
	ParHouse ph0(ptVertex1,-vecMaleX,vecMaleY,-vecMaleZ,abs(vecMaleX.dotProduct(ptVertex1-ptVertex5))*10,abs(vecMaleY.dotProduct(ptVertex1-ptVertex2)),dFemaleDepth,1,1,1);
	ph0.setRoundType(_kNotRound);
	_Beam1.addTool(ph0);
//	Body bd0=ph0.cuttingBody();bd0.vis(19);
//ptVertex1.vis(2);vecH0X.vis(ptVertex1);vecH0Y.vis(ptVertex1);vecH0Z.vis(ptVertex1);
}*/

if(dDepth==0){
	Vector3d vecH1X=ptVertex2-ptVertex3;vecH1X.normalize();
	Vector3d vecH1Y=ptVertex4-ptVertex3;vecH1Y.normalize();
	Vector3d vecH1Z=-vecMaleZ;	
	ParHouse ph1(ptVertex3, vecH1X, vecH1Y, vecH1Z, (ptVertex2-ptVertex3).length(), U(1000), dFemaleDepth,1,1,1);
	_Beam1.addTool(ph1);
//	Body bd1=ph1.cuttingBody();bd1.vis(19);
//ptVertex3.vis(2);vecH1X.vis(ptVertex3);vecH1Y.vis(ptVertex3);vecH1Z.vis(ptVertex3);

}
else if (dFemaleDepth>0){
	PLine pl1(vecMaleZ);
	pl1.addVertex(ptVertex2);
	pl1.addVertex(ptVertex3);
	Point3d pt1=pl1.ptMid();

	Vector3d vecH2X=ptVertex5-pt1;vecH2X.normalize();
	Vector3d vecH2Y=ptVertex4-pt1;vecH2Y.normalize();	
	Vector3d vecH2Z=-vecMaleZ;	
	ParHouse ph2(pt1,vecH2X, vecH2Y,vecH2Z,U(500),U(500),dFemaleDepth,1,1,1);
	if (sCleanInside == arSYesNo[1])
		_Beam1.addTool(ph2);
//	Body bd2=ph2.cuttingBody();bd2.vis(1);
	//pt1.vis(2);vecH2X.vis(pt1);vecH2Y.vis(pt1);vecH2Z.vis(pt1);

	Vector3d vecH3X=ptVertex2-ptVertex3;vecH3X.normalize();
	Vector3d vecH3Y=ptVertex4-ptVertex3;vecH3Y.normalize();	
	Vector3d vecH3Z=-vecMaleZ;
	ParHouse ph3(ptVertex3,vecH3X, vecH3Y,vecH3Z,(pt1-ptVertex3).length(),U(1000),dFemaleDepth,1,1,1);
	if (sCleanInside == arSYesNo[1])
		_Beam1.addTool(ph3);
//	Body bd3=ph3.cuttingBody();bd3.vis(2);
	//ptVertex3.vis(2);vecH3X.vis(ptVertex3);vecH3Y.vis(ptVertex3);vecH3Z.vis(ptVertex3);


	Vector3d vecH4X=ptVertex5-ptVertex2;vecH4X.normalize();
	Vector3d vecH4Y=pt1-ptVertex2;vecH4Y.normalize();
	Vector3d vecH4Z=-vecMaleZ;
	ParHouse ph4(ptVertex2,vecH4X, vecH4Y,vecH4Z,U(1000),(pt1-ptVertex2).length(),dFemaleDepth,1,1,1);
	if (sCleanInside == arSYesNo[1])
		_Beam1.addTool(ph4);
//	Body bd4=ph4.cuttingBody();bd4.vis(3);
	ptVertex2.vis(2);vecH4X.vis(ptVertex2);vecH4Y.vis(ptVertex2);vecH4Z.vis(ptVertex2);
	
	// extract contour of male beam
	Body bdMale = _Beam[0].realBody();
	// subtract lateral body as milling contour will grow
	Body  bdLateral2 (ptLateral,vec1,vec2,vec3,U(1000),dDepth*2,_Beam0.dD(_Y1)*2,0,1,0);
	
	//Version 2.7  15.03.2010   th@hsbCAD.de
	PlaneProfile ppTool=bdMale.shadowProfile(Plane(_Pt0,vecH4Z));
	ppTool.intersectWith(_Beam1.envelopeBody().shadowProfile(Plane(_Pt0,vecH4Z)));		
	ppTool.subtractProfile(bdLateral2 .shadowProfile(Plane(_Pt0,vecH4Z)));	
	//bdMale.shadowProfile(Plane(_Pt0,vecH4Z)).vissubtractProfile
	//bdMale.subPart(bdLateral2);
	PlaneProfile pp = ppTool;//bdMale.shadowProfile(Plane(_Pt0,vecH4Z));
	
	PLine plContour[] = pp.allRings();
	int bIsOp[] = pp.ringIsOpening();
	// find interecting contour and create a free profile of it to mill entire tool contour
	for (int i = 0; i < plContour.length(); i++)
	{
		PlaneProfile pp0 = _Beam[1].envelopeBody().shadowProfile(Plane(_Pt0,vecH4Z));
		pp0.shrink(-U(20));
		pp0.intersectWith(PlaneProfile(plContour[i]));
		if (!bIsOp[i] && pp0.area() > U(10))
		{
			plContour = pp0.allRings();
			//pp0.vis(5);
			if (plContour.length() > 0)
			{
				Point3d ptFPCen;
				ptFPCen.setToAverage(plContour[0].vertexPoints(TRUE));
				plContour[0].transformBy(vecH4Z * vecH4Z.dotProduct(ptVertex2-pp0.coordSys().ptOrg()));
				FreeProfile fp(plContour[0],ptFPCen);	
				fp.setDepth(dFemaleDepth);		
				fp.cuttingBody().vis(1);
				_Beam[1].addTool(fp);
				break;
			}
		}
			
	}
}


// pegs
Line lnMaleX(_Beam0.ptCen(),vecMaleX);
Plane plnFemaleSide(_Beam1.ptCen()-_Z1*_Beam0.dD(_Z1),_Z1);
Point3d ptTExtr1=lnMaleX.intersect(plnHead,0);
Point3d ptTExtr2=lnMaleX.intersect(plnFemaleSide,0);
Point3d ptBc = ptTExtr2+vecMaleX*(abs(vecMaleX.dotProduct(ptTExtr2-ptTExtr1)))*.5-vecCutOut*(dDepth/sin(dAng)*.5);//Aligning in midpoint of tenon along male X axis
ptBc+= vecMaleZ*_Beam1.dD(vecMaleZ)*0.6;//Moving out from female beam along _Y1
ptBc += vecMaleX*dMaleXOff;//Moving offset along male X axis
ptBc += vecFemaleX*dFemaleXOff;//Moving offset along female X axis


//Moving centerpoints when there are more than one peg
ptBc += vecMaleX* ((dPegDiam*0.5*(nPegQty-1)) + (dPSp*(nPegQty-1))/2);

for (int i=0; i<nPegQty;i++)
{
	Drill dr(ptBc- vecMaleX*((dPSp+dPegDiam)*i), ptBc-(vecMaleX*(dPSp+dPegDiam)*i)-vecMaleZ*_Beam1.dD(vecMaleZ)*1.2, dPegDiam*0.5);
	_Beam1.addTool(dr);
	if (nDrillMale)
	{
		_Beam0.addTool(dr);
	}	
}

Point3d ptDraw = ptBc- vecMaleX*(((dPSp+dPegDiam)*(nPegQty-1))/2);
PLine pl(_Y1);
PLine pl2(_Y1);
PLine pl3(_Y1);
pl.addVertex(ptDraw+_Y1*(_Y1.dotProduct(_Beam1.ptCen()-ptDraw)-U(15)));
pl.addVertex(ptDraw+_Y1*(_Y1.dotProduct(_Beam1.ptCen()-ptDraw)+U(15)));
pl2.addVertex(ptDraw-_Z1*U(15)+_Y1*_Y1.dotProduct(_Beam1.ptCen()-ptBc));
pl2.addVertex(ptDraw+_Z1*U(15)+_Y1*_Y1.dotProduct(_Beam1.ptCen()-ptBc));
pl3.addVertex(ptDraw-_X1*U(15)+_Y1*_Y1.dotProduct(_Beam1.ptCen()-ptBc));
pl3.addVertex(ptDraw+_X1*U(15)+_Y1*_Y1.dotProduct(_Beam1.ptCen()-ptBc));
dspl.draw(pl);
dspl.draw(pl2);
dspl.draw(pl3);













#End
#BeginThumbnail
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
/+8Y(KWKD[=ZFUC5['__9
`











#End
