#Version 7
#BeginDescription
DE erzeugt eine klassische T-Verbindung eines Tiroler Fachwerks
EN creates a classical T-connection of a tyrolean post and beam construction
Version 1.4   01.08.2006   sr@hsb-cad.com
   - bugFix
Version 1.2   03.07.2006   th@hsbCAD.de
DE Optionen zur Bohrungsausrichtung erweitert
   - bugFix Sprachunabhängigkeit
EN options for alitgnment of drills enhanced
   - bugFix language dependency

Version 1.1   27.06.2006   sr@hsb-cad.com
DE neue Option zur Ausrichtung der Bearbeitung
EN new option to align tool

Version 1.0   15.06.2006   sr@hsb-cad.com







#End
#Type X
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
//v. 1.4: initial version (01/Agt/2006) 
//Author: Santiago Ramírez (sr@hsb-cad.com)

U(1,"mm");

PropDouble dMaleDepth(0,U(0),T("First Beam cut depth"));


// peg properties
PropDouble dPegNum(1, U(0), T("Peg Number"));
PropDouble dPegDiam(2, U(3), T("Peg diameter"));
PropDouble dPegOffsetX(3, U(0), T("Peg offset X"));
PropDouble dPegOffsetY(4, U(0), T("Peg offset Y"));

String strDrillIn[] = {T("First"), T("Second"), T("Both")};
PropString prStrDrillIn (1, strDrillIn, T("Drill in Beam"), 0);

String strMaleFemale[] = {T("First"), T("Second")};
PropString prStrMaleFemale(2, strMaleFemale, T("Beam up front"), 0);

String strError = ("\n"+T("Male depth can not be used!"));


// bOnInsert                     	
if(_bOnInsert){
		_Beam.append(getBeam(T("Select first beam")));
		_Beam.append(getBeam(T("Select second beam")));
		//_Pt0 = getPoint(T("select insertion point"));
		showDialog();
		return;
	}
	
// declare standards
Beam bm[0];
if (_Beam.length() < 2)
	return;
	
//_PtMin.vis();
//_PtMax.vis();
//_Pt0.vis();

//_Z0=_ZU;
//_Z1=_ZU;

//_X0.vis(_Pt0);
//_Y0.vis(_Pt0);
//_Z0.vis(_Pt0);

//_X1.vis(_Pt0);
//_Y1.vis(_Pt0);
//_Z1.vis(_Pt0);


//male beam Width
double dMlBmW=_Beam0.dD(_Y0);
double dMlBmH=_Beam0.dD(_Z0);


// some ints
int nMaleFemale = strMaleFemale.find(prStrMaleFemale);
int nDrillIn = strDrillIn.find(prStrDrillIn);



if(dMaleDepth>dMlBmW*.5)
{
	reportMessage(strError );
	return;
}


//female beam Width
double dFmBmW=_Beam1.dD(_Y1);
double dFmBmH=_Beam1.dD(_Z1);



//intersection body
Body bdMlBm=_Beam0.envelopeBody();
Body bdFmBm=_Beam1.envelopeBody();

bdMlBm.intersectWith(bdFmBm);
//intersection central point
Point3d ptCenInt=bdMlBm.ptCen();
//ptCenInt.vis(3);
//bdMlBm.vis(3);



//beam up front
int nUpFront=1;
if(nMaleFemale == 1) //female beam up front
	nUpFront=-1;

//vec X Male
if(_X0.dotProduct(_YU)<=0)
	_X0=-_X0;

Vector3d vecXMale= _X0;
vecXMale.normalize();
//vecXMale.vis(_Pt0,0);
//vecY male
Vector3d vecYMale(vecXMale.crossProduct(_Z0));
//vecYMale.vis(_Pt0,3);


if(vecXMale.dotProduct(_X1)>0)
_X1=-_X1;
//vecXFemale
Vector3d vecXFemale=_X1;
vecXFemale.normalize();
//vecXFemale.vis(_Pt0,0);
//vecY Female
Vector3d vecYFemale(vecXFemale.crossProduct(_Z1));
//vecYFemale.vis(_Pt0,3);



int nDir=1;
//male beam reference Points
Point3d ptMlBmptL=_Beam0.ptCen()-(vecYMale*(dMlBmW*.5));
//ptMlBmptL.vis(2);
Point3d ptMlBmptR=_Beam0.ptCen()+(vecYMale*(dMlBmW*.5));
//ptMlBmptR.vis(1);

//Female Beam reference lines
Point3d ptFlBmptL=_Beam1.ptCen()-(vecYFemale*(dFmBmW*.5));
//ptFlBmptL.vis(3);
Point3d ptFlBmptR=_Beam1.ptCen()+(vecYFemale*(dFmBmW*.5));
//ptFlBmptR.vis(6);


if(vecXMale.dotProduct(vecYFemale)>0)
{
	vecYFemale=-vecYFemale;
	//vecYFemale.vis(_Pt0,3);
	if(vecXFemale.dotProduct(vecYMale)<0)
		vecYMale=-vecYMale;
		//vecYMale.vis(_Pt0,3);
	//male beam reference Points
	ptMlBmptL=_Beam0.ptCen()-(-vecYMale*(dMlBmW*.5));
	//ptMlBmptL.vis(2);
	ptMlBmptR=_Beam0.ptCen()+(-vecYMale*(dMlBmW*.5));
	//ptMlBmptR.vis(1);

	//Female Beam reference lines
	ptFlBmptL=_Beam1.ptCen()-(-vecYFemale*(dFmBmW*.5));
	//ptFlBmptL.vis(3);
	ptFlBmptR=_Beam1.ptCen()+(-vecYFemale*(dFmBmW*.5));
	//ptFlBmptR.vis(6);
	nDir=-1;
}

//reference lines

	/////male
	Line lnMlbL(ptMlBmptL,vecXMale);	
	Line lnMlbR(ptMlBmptR,vecXMale);
	//lnMlbL.vis(1);
	//lnMlbR.vis(2);
	
	/// female
	Line lnFmL(ptFlBmptL,vecXFemale);	
	Line lnFmR(ptFlBmptR,vecXFemale);
	//lnFmL.vis(6);
	//lnFmR.vis(7);
	
//Central zone points
Point3d ptCtPointBL=lnMlbL.closestPointTo(lnFmR);
Point3d ptCtPointTL=lnMlbL.closestPointTo(lnFmL);
Point3d ptCtPointBR=lnMlbR.closestPointTo(lnFmR);
Point3d ptCtPointTR=lnMlbR.closestPointTo(lnFmL);
//ptCtPointBL.vis(1);
//ptCtPointTL.vis(2);
//ptCtPointBR.vis(1);
//ptCtPointTR.vis(2);



Line lnBL(ptCtPointBL,_Z1);
Point3d ptBL=lnBL.closestPointTo(ptCenInt);
//ptBL.vis(3);

Line lnTR(ptCtPointTR,_Z1);
Point3d ptTR=lnTR.closestPointTo(ptCenInt);
//ptTR.vis(3);


/////depth small cut
//male small cut direction
Vector3d vecSllCt(ptCtPointTR-ptCtPointTL);
vecSllCt.normalize();

Vector3d vecDirect(vecSllCt.crossProduct(_Z0));
//vecDirect.vis(ptCtPointTL,3);

//reference points male cuts
Point3d ptTopCut=ptCtPointTL+(vecSllCt*dMaleDepth);
//ptTopCut.vis();
Point3d ptBotCut=ptCtPointBR-(vecSllCt*dMaleDepth);
//ptBotCut.vis();
//depth cut
	//top
BeamCut BcDthT(ptTopCut,vecDirect,vecSllCt,_Z0,U(20),dMaleDepth+U(10),dMlBmH*2,nDir*1,-1,0);   
//BcDthT.cuttingBody().vis(3); // small cut
_Beam0.addTool(BcDthT);

	//bott
BeamCut BcDthB(ptBotCut,vecDirect,vecSllCt,_Z0,U(20),dMaleDepth+U(10),dMlBmH*2,nDir*(-1),1,0);
//BcDthB.cuttingBody().vis(3); //small cut
_Beam0.addTool(BcDthB);

//// big cut male beam
//male big cutdirection
Vector3d vecBigCtT(ptTopCut-ptCtPointBL);
Vector3d aux=vecBigCtT;
aux.normalize();
//vecBigCtT.vis(ptCtPointBL,3);
//vector direct Big cut Top 
Vector3d vecDirBigCtT(_Z0.crossProduct(vecBigCtT));
//vecDirBigCtT.normalize();
//vecDirBigCtT.vis(ptCtPointBL,2);

//big cut
	//top
BeamCut BcBgT(ptCtPointBL,aux,vecDirBigCtT,_Z0,     vecBigCtT.length(),dMaleDepth,dMlBmH*2,    1,nDir*1,0);
//BcBgT.cuttingBody().vis(2);  //  big cut
_Beam0.addTool(BcBgT); 

/// big cut male beam
//male big cutdirection

Vector3d vecBigCtB(ptBotCut-ptCtPointTR);
Vector3d auxB=vecBigCtB;
auxB.normalize();

//vector direct Big cut Top 
Vector3d vecDirBigCtB(_Z0.crossProduct(vecBigCtB));
vecDirBigCtB.normalize();
//vecDirBigCtB.vis(ptCtPointBL,2);

	//bott
BeamCut BcBgB(ptCtPointTR,auxB,vecDirBigCtT,_Z0,      vecBigCtT.length(),dMaleDepth,dMlBmH*2,    1,nDir*(-1),0);
//BcBgB.cuttingBody().vis(2);  //big cut
_Beam0.addTool(BcBgB);


//Male cut
BeamCut BcMlBm(ptCenInt,_X1,_Y1,_Z1,500,dFmBmW,dFmBmH,0,0,nUpFront*-1);  
//BcMlBm.cuttingBody().vis(9);
_Beam0.addTool(BcMlBm);


//Female cut
Vector3d auxF(aux.crossProduct(_Z1));
Vector3d vecF=auxF;
vecF.normalize();
//auxF.vis(ptCtPointBL,3);
//lines top and bottom
Line lnFmCutT(ptCtPointTR,vecBigCtT);
Line lnFmCutB(ptCtPointBL,auxF);

//line intersection
Point3d ptFmLnInt=(lnFmCutT.closestPointTo(lnFmCutB));
Vector3d vecFmBot(ptCtPointBL-ptFmLnInt);

BeamCut BcFmBmT(ptBL,aux,vecF,_Z1,vecBigCtT.length(),vecFmBot.length(),dFmBmH,1,nDir*1,nUpFront*1); 
//BcFmBmT.cuttingBody().vis(9);
_Beam1.addTool(BcFmBmT);

BeamCut BcFmBmB(ptTR,aux,vecF,_Z1,vecBigCtT.length(),vecFmBot.length(),dFmBmH,-1,nDir*(-1),nUpFront*1);  
//BcFmBmB.cuttingBody().vis(9);
_Beam1.addTool(BcFmBmB);


//peg max distance
Plane plMaleTop(ptTopCut,vecYFemale);
//plMaleTop.vis(3);
Plane plMaleBot(ptBotCut,vecYFemale);
//plMaleBot.vis(3);

//vector peg Y direction
Vector3d vecPegYdir(ptTopCut-ptCtPointTR);
Vector3d auxPegY=vecPegYdir;
auxPegY.normalize();


Line lnPeg(_Pt0,vecBigCtB);
//lnPeg.vis(3);

Point3d ptPegTp= lnPeg.intersect(plMaleTop,0);
Point3d ptPegTop=ptPegTp+(auxPegY*dPegOffsetY);
//ptPegTop.vis(3);
Point3d ptPegBt= lnPeg.intersect(plMaleBot,0);
Point3d ptPegBot=ptPegBt+(auxPegY*dPegOffsetY);
//ptPegBot.vis(3);

//vector Peg dir
Vector3d vecPeg(ptPegTop-ptPegBot);

//vector peg X direction
Vector3d auxPeg=vecPeg;
auxPeg.normalize();
//points location with offset X Y 
ptPegTop=ptPegTp+(auxPeg*dPegOffsetX)+(auxPegY*dPegOffsetY);
ptPegBot=ptPegBt+(auxPeg*dPegOffsetX)+(auxPegY*dPegOffsetY);
//vecPeg.vis(ptPegBot,2);
//make pegs
if(dPegNum>0)
{
	for(int i=0;i<dPegNum;i++)
	{
		//x distance 
		double dPegXdist=vecPeg.length();
		Point3d ptDrill[dPegNum];
		double dDistDrill=dPegXdist / (dPegNum+1);
		ptDrill[i]=ptPegBot-_Z0*dMlBmH*.5+(auxPeg*  (  (i+1)*dDistDrill)   );
			
		Drill dllBm(ptDrill[i],_Z0,U(300),dPegDiam*.5);
		dllBm.cuttingBody().vis(3);
		if(nDrillIn == 0 || nDrillIn == 2)
			_Beam0.addTool(dllBm);	
		if(nDrillIn == 1 || nDrillIn == 2)
			_Beam1.addTool(dllBm);				
				
	}
}
//display
double dSize = Unit(25, "mm");
	Display dspl (1);
	PLine pl1(vecYMale);
	PLine pl2(vecYMale);
	pl1.addVertex(_Pt0+vecXMale*U(10));
	pl1.addVertex(_Pt0-vecXMale*U(10));
	pl2.addVertex(_Pt0-vecYFemale*U(10));
	pl2.addVertex(_Pt0+vecYFemale*U(10));
	dspl.draw(pl1);
	dspl.draw(pl2);
/*

_X0.vis(_Pt0);
_Y0.vis(_Pt0);
_Z0.vis(_Pt0);

_X1.vis(_Pt0);
_Y1.vis(_Pt0);
_Z1.vis(_Pt0);

*/


#End
#BeginThumbnail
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
6Y"\?^^M,B6PV[_Y"<O\`OG^=!)__V0``
`



#End
