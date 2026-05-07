#Version 7
#BeginDescription
This TSL dimension the first and second Jack.

v: 1.4 (Bug Fix) Date: 14/Jun/2007, Mody fy: Roberto Hallo (rh@hsb-cad.com)
v: 1.3 (Bug Fix) Date: 6/Jun/2007, Mody fy: Roberto Hallo (rh@hsb-cad.com)
v: 1.2 (Changed to use in MultiWalls too) Date: 1/Jun/2007, Mody fy: Roberto Hallo (rh@hsb-cad.com)
v: 1.1 (Changed Dim Points) Date: 31/Jan/2007, Mody fy: Roberto Hallo (rh@hsb-cad.com)
v: 1.0 first release  Date: 23/Oct/2006  Author: Alberto Jena (aj@hsb-cad.com)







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

Unit(1,"mm"); // script uses mm

//Used to set the distance to the element.
PropDouble dDimOff(0,U(350),T("Offset dimension lines"));

PropString sDimLayout(0,_DimStyles,T("Dimension layout"));

String sArSide[] = {T("Start (LH)"), T("End (RH)")};
PropString sSide (1,sArSide,T("Dimension Second Jack"),0);
int nSide = sArSide.find(sSide, 0);

String sArDimTo[] = {T("Start"), T("Center"), T("End")};
PropString sDimTo (2,sArDimTo,T("Dimension to"),0);
int nDimTo = sArDimTo.find(sDimTo, 0);

if (_bOnInsert) {
  Viewport vp = getViewport(T("Select a viewport")); // select viewport
  _Viewport.append(vp);

  showDialogOnce();
  return;
}

// do something for the last appended viewport only
if (_Viewport.length()==0) return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
Element el = vp.element();
CoordSys csEl = el.coordSys();
//Vectors in model space
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();

//Vectors in paper space
Vector3d vxps = _XW;//vx; vxps.transformBy(ms2ps);
Vector3d vyps = _YW;//vy; vyps.transformBy(ms2ps);
Vector3d vzps = _ZW;//vz; vzps.transformBy(ms2ps);

//PlaneProfile profNetto(int nZoneIndex) const; 
PlaneProfile ppShape=el.profBrutto(0);
PLine plElementAll[]=ppShape.allRings();
PLine plElement=plElementAll[0];

double dVpScale = ps2ms.scale();
Display dp(-1);
dp.dimStyle(sDimLayout, dVpScale); // dimstyle was adjusted for display in paper space, sets textHeight

Beam arBm[] = el.beam();
Beam arBmHori[] = vy.filterBeamsPerpendicularSort(arBm);

ElementMulti elMulti = (ElementMulti) el;

Opening op[]=elMulti.opening();

int nOp =0;
Body arBdOp [0];
//if(op.length() != 0 && elMulti.bIsValid())
//if(op.length() != 0 )
{

//                                          Anno Sportel
//-----------------------------------------------------------------------------------------------

Beam arBmModule[0];
String arSModuleName[0];

for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	if( bm.module() != "" ){
		arBmModule.append(bm);
		arSModuleName.append(bm.module());
				
	}
}

//Remove beams turned
	for(int i = 0; i<arBmModule.length(); i++)
	{
		if(arBmModule[i].dD(vx)>arBmModule[i].dD(vz))
		{
			arBmModule.removeAt(i);
			arSModuleName.removeAt(i);
			i=-1;
		}
		
	}

//Sort beams per module
Beam bmSort;
String sSort;
for(int s1=1;s1<arBmModule.length();s1++){
	int s11 = s1;
	for(int s2=s1-1;s2>=0;s2--){
		if( arSModuleName[s11] > arSModuleName[s2] ){
			sSort = arSModuleName[s2];		arSModuleName[s2] = arSModuleName[s11];	arSModuleName[s11] = sSort;
			bmSort = arBmModule[s2];		arBmModule[s2] = arBmModule[s11];			arBmModule[s11] = bmSort;

			s11=s2;
		}
	}
}

Body bdModule;
Plane pnModule( el.ptOrg() - el.vecZ() * 0.5 * el.dBeamWidth(), el.vecZ());
PlaneProfile ppModule(pnModule);
if( arSModuleName.length() == 0 || arSModuleName.length() != arBmModule.length() ){
	return;
}
String sCurrentModuleName = arSModuleName[0];

double arDHatch[0];
Point3d arPtMinModule[0];
Point3d arPtMaxModule[0];

Body arBdModule[0];
Point3d arPtModule[0];
for( int i=0;i<arBmModule.length();i++ ){
	Beam bm = arBmModule[i];
	String sModuleName = arSModuleName[i];

	Body bd = bm.realBody();//bd.vis(i);
	Vector3d vTransform = el.vecZ() * el.vecZ().dotProduct(pnModule.ptOrg() - bd.ptCen());
	bd.transformBy(vTransform);
	PlaneProfile ppBm = bd.getSlice(pnModule);
	//ppBm.vis(1);
	Point3d ptC = bm.ptCen();
	
	if( i == (arBmModule.length() - 1) ){
		if( sCurrentModuleName == sModuleName ){
			sCurrentModuleName = "LASTMODULE";
			ppModule.unionWith(ppBm);
			ppModule.vis(i);
		}
		else{
			arBmModule.append(bm);
			arSModuleName.append(bm.module());
		}
	}
	
	if( sModuleName != sCurrentModuleName ){
		ppModule.shrink(-U(1));//increase planeprofile with 1 mm
		ppModule.shrink(U(1));//decrease planeprofile with 1 mm
		PLine arPl[] = ppModule.allRings();
		int arBRingIsOpening[] = ppModule.ringIsOpening();
		for( int j=0;j<arPl.length();j++ ){
			if( arBRingIsOpening[j] )continue;
			
			bdModule.addPart( Body(arPl[j], el.vecZ()) );
			for( int k=0;k<arPl.length();k++ ){
				if( !arBRingIsOpening[k] )continue;
				
				bdModule.subPart( Body(arPl[k], el.vecZ()) );
			}
		}
		
		arBdModule.append(bdModule);
		arPtModule.append(bdModule.ptCen());
		
		ppModule = PlaneProfile(pnModule);
		bdModule = Body();
	}
	ppModule.unionWith(ppBm);
	//	ppModule.vis(i);
	sCurrentModuleName = sModuleName;
}

//sort modules.
Body bdSort;
Point3d ptSort;
for(int s1=1;s1<arBdModule.length();s1++){
	int s11 = s1;
	for(int s2=s1-1;s2>=0;s2--){
		if( el.vecX().dotProduct(arPtModule[s11] - el.ptOrg()) < el.vecX().dotProduct(arPtModule[s2] - el.ptOrg()) ){
			ptSort = arPtModule[s2];			arPtModule[s2] = arPtModule[s11];			arPtModule[s11] = ptSort;
			bdSort = arBdModule[s2];			arBdModule[s2] = arBdModule[s11];			arBdModule[s11] = bdSort;

			s11=s2;
		}
	}
}

Line lnX(el.ptOrg(), vx);
double dMinimumOpeningSize = U(250);
for( int i=0;i<arBdModule.length();i++ ){
	Body bdModule = arBdModule[i];
	
	Point3d ptModuleMin;
	Point3d ptModuleMax;
	
	Point3d arPtModule[] = bdModule.allVertices();
	arPtModule = lnX.orderPoints(arPtModule);
	if( arPtModule.length() > 1 ){
		ptModuleMin = arPtModule[0];
		ptModuleMax = arPtModule[arPtModule.length() - 1];
	}
	else{
		return;
	}
	
	double dModuleSize = abs(vx.dotProduct(ptModuleMax - ptModuleMin));
	
	if( dModuleSize < dMinimumOpeningSize ){
		
		arBdModule.removeAt(i);
		i--;
		//Not an opening
		continue;
	}
	
	Point3d arPtFromModuleToDim[] = { ptModuleMin, ptModuleMax};
	DimLine dimLine(el.ptOrg() - vy * U(10) * dVpScale, vx, vy);
	Dim dim(dimLine, arPtFromModuleToDim, "<>", "<>", _kDimPar, _kDimNone);
	dim.transformBy(ms2ps);
	//dp.draw(dim);

}
//-----------------------------------------------------------------------------------------------
//                                          Anno Sportel
//-----------------------------------------------------------------------------------------------


Beam arBmJackUp[0];
Vector3d vecElY = -vy;
for (int i=0; i<arBm.length(); i++)
{
	if (arBm[i].type()==_kSFJackOverOpening)
	{
		arBmJackUp.append(arBm[i]);
	}
}

if(arBmJackUp.length() ==0)
{
	for (int i=0; i<arBm.length(); i++)
	{
		if (arBm[i].type()==_kSFJackUnderOpening)
		{
			arBmJackUp.append(arBm[i]);
		}
	}
	vecElY = vy;

}

	arBmJackUp = vx.filterBeamsPerpendicularSort(arBmJackUp);

	Beam arBmTransom [0];
	for(int i=0; i<arBmJackUp.length(); i++)
	{
		Body bdJack = arBmJackUp[i].envelopeBody();
		bdJack.transformBy(vecElY *U(1,"inch"));
		Body bdj = bdJack;
		bdj.transformBy(ms2ps);
		bdj.vis(1);

		Beam bmTransom [] = bdJack.filterGenBeamsIntersect(arBmHori);
		arBmTransom.append(bmTransom [0] );
		Body bdTransom = bmTransom [0].envelopeBody();
		bdTransom.transformBy(-vecElY *U(1,"inch"));
		Body bd = bdTransom;
		bd.transformBy(ms2ps);
		bd.vis(i);
	 
		Beam bmNewJacks [] = bdTransom.filterGenBeamsIntersect(arBmJackUp);
		i = i + bmNewJacks.length()-1;
	}

	for(int j = 0; j< arBmTransom.length();j++ )
	{
		Body bdModule = arBdModule[0];
		Point3d ptWidth [] = bdModule.extremeVertices(vx);
		
		Point3d ptHeight [] = bdModule.extremeVertices(vy);
		//Point3d ptHeight [] = bdModule.extremeVertices(-vecElY);
		
		double dWidth = arBmTransom[j].solidLength();
		double dHeight = abs(vy.dotProduct(ptHeight [0] - ptHeight [ptHeight.length()-1]));
		
		Point3d ptBody [] = arBmTransom[j].envelopeBody().extremeVertices(vx);
		
		Body bdToAdd (ptBody [0], vx,-vy,vz, dWidth, dHeight, el.dBeamWidth()*2, 1,1,0 );
		
		arBdOp.append(bdToAdd);
	}

}
/*
else
{
	
	for(int j = 0; j< op.length();j++ )
	{
		PLine plOp= op[j].plShape();
		Body bdToAdd (plOp, vz*U(40), 0);
		arBdOp.append(bdToAdd);
		
	}
	
}
*/
Beam arBmJackUp[0], arBmJackDown[0] ;
for (int i=0; i<arBm.length(); i++)
{
	if (arBm[i].type()==_kSFJackOverOpening)
	{
		arBmJackUp.append(arBm[i]);
	}
	if (arBm[i].type()==_kSFJackUnderOpening )
	{
		arBmJackDown.append(arBm[i]);
	}

}

if (arBmJackUp.length()<0 || arBmJackDown.length()<0 )
	return;

Vector3d vDir=vx;
if (nSide)
	vDir=-vDir;

arBmJackUp = vx.filterBeamsPerpendicularSort(arBmJackUp);
arBmJackDown = vx.filterBeamsPerpendicularSort(arBmJackDown);

PlaneProfile ppElMulti = elMulti.profBrutto(0);
PLine arPl[] = ppElMulti.allRings();
int arNRingIsOpening[] = ppElMulti.ringIsOpening();


for (int i=0; i<arBdOp.length(); i++)
{
	Body bd = arBdOp[i];
	bd.transformBy(ms2ps);
	//bd.vis(i);
}

//for (int i=0; i<op.length(); i++)
for (int i=0; i<arBdOp.length(); i++)
{
	Point3d ptDimUp[0];
	Point3d ptDimDown[0];
	Beam arBmToDimUp[0];
	Beam arBmToDimDown[0];
	
	Body bdUp = arBdOp[i];
	Body bdDown = arBdOp[i];
	bdUp.transformBy(vy*U(5,"inch"));
	//bdUp.transformBy(ms2ps);
	//bdUp.vis(1);

	bdDown.transformBy(-vy*U(5,"inch"));
	//bdDown.transformBy(ms2ps);
	//bdDown.vis(1);

	
	//PLine plOp= op[i].plShape();
	//Body bdUp(plOp, vz*U(40), 0);
	//Body bdDown(plOp, vz*U(40), 0);
	//bdUp.transformBy(vy*U(150));
	//bdDown.transformBy(-vy*U(150));
	
	for (int j=0; j<arBmJackUp.length(); j++)
	{
		if (bdUp.hasIntersection(arBmJackUp[j].envelopeBody(FALSE, TRUE)))
		{
			arBmToDimUp.append(arBmJackUp[j]);
		}
		
	}
	
	for (int j=0; j<arBmJackDown.length(); j++)
	{
		Body bdd = arBmJackDown[j].envelopeBody(FALSE, TRUE);
		//bdd.transformBy(ms2ps);
		//bdd.vis(5);
	if (bdDown.hasIntersection(arBmJackDown[j].envelopeBody(FALSE, TRUE)))
		{
			arBmToDimDown.append(arBmJackDown[j]);
		}
		
	}
	if (arBmToDimUp.length()>=2)
	{
		Line lnX (arBmToDimUp[0].ptCen(), vx);
		//Line lnDir (arBmToDimUp[0].ptCen(), vDir);
		
		Point3d ptAux1[]=arBmToDimUp[0].envelopeBody().intersectPoints(lnX);
		ptDimUp.append(ptAux1[0]);
	
		//sort Jacks using Direction vector
		arBmToDimUp= vDir.filterBeamsPerpendicularSort(arBmToDimUp);
		
		//-----------------RH (2007-01-31)		
		Point3d ptExt1L [] = arBmToDimUp[0].envelopeBody().extremeVertices(vx);
		Point3d ptExt1L1 = ptExt1L [0];
		
		Point3d ptExt1R [] = arBmToDimUp[0].envelopeBody().extremeVertices(-vx);
		Point3d ptExt1R1 = ptExt1R [0];
		
		Point3d ptExt2L [] = arBmToDimUp[1].envelopeBody().extremeVertices(vx);
		Point3d ptExt2L1 = ptExt2L [0];
		
		Point3d ptExt2R [] = arBmToDimUp[1].envelopeBody().extremeVertices(-vx);
		Point3d ptExt2R1 = ptExt2R [0];
		//------------------

		//Point3d ptAux2[]=arBmToDimUp[1].envelopeBody().intersectPoints(lnDir);
		//-------------------------RH (2007-01-31)	
		Point3d ptAux2[0];
		ptAux2.append(ptExt2L1);
		ptAux2.append(ptExt2R1);
		
		Line lnDir (ptExt2L1, vDir);
		ptAux2 = lnDir.orderPoints(ptAux2);
		//-------------------------------
		LineSeg lnSeg (ptAux2[0],ptAux2[ptAux2.length()-1]);
		
		if (nDimTo==0)
		{
			ptDimUp.append(lnSeg.ptStart());
		}
		else if (nDimTo==1)
		{
			ptDimUp.append(lnSeg.ptMid());
		}
		else if (nDimTo==2)
		{
			ptDimUp.append(lnSeg.ptEnd());
		}
	}
	
	if (arBmToDimDown.length()>=2)
	{
		Line lnXDown (arBmToDimDown[0].ptCen(), vx);
		//Line lnDir (arBmToDimDown[0].ptCen(), vDir);
		
		Point3d ptAux1[]=arBmToDimDown[0].envelopeBody().intersectPoints(lnXDown);
		ptDimDown.append(ptAux1[0]);
	
		//sort Jacks using Direction vector
		arBmToDimDown= vDir.filterBeamsPerpendicularSort(arBmToDimDown);
		
		//-----------------RH (2007-01-31)		
		Point3d ptExt1L [] = arBmToDimDown[0].envelopeBody().extremeVertices(vx);
		Point3d ptExt1L1 = ptExt1L [0];
		
		Point3d ptExt1R [] = arBmToDimDown[0].envelopeBody().extremeVertices(-vx);
		Point3d ptExt1R1 = ptExt1R [0];
		
		Point3d ptExt2L [] = arBmToDimDown[1].envelopeBody().extremeVertices(vx);
		Point3d ptExt2L1 = ptExt2L [0];
		
		Point3d ptExt2R [] = arBmToDimDown[1].envelopeBody().extremeVertices(-vx);
		Point3d ptExt2R1 = ptExt2R [0];
		//------------------

		//Point3d ptAux2[]=arBmToDimDown[1].envelopeBody().intersectPoints(lnDir); 
		//-------------------------RH (2007-01-31)	
		Point3d ptAux2[0];
		ptAux2.append(ptExt2L1);
		ptAux2.append(ptExt2R1);
		
		Line lnDir (ptExt2L1, vDir);
		ptAux2 = lnDir.orderPoints(ptAux2);
		//-------------------------------
		LineSeg lnSeg (ptAux2[0],ptAux2[ptAux2.length()-1]);
		
		if (nDimTo==0)
		{
			ptDimDown.append(lnSeg.ptStart());
		}
		else if (nDimTo==1)
		{
			ptDimDown.append(lnSeg.ptMid());
		}
		else if (nDimTo==2)
		{
			ptDimDown.append(lnSeg.ptEnd());
		}
	}

	if (ptDimUp.length()>1)
	{
		DimLine dlBmUp(ptDimUp[0]+ vy*dDimOff, vx, vy);
		Dim dimBeamUp (dlBmUp, ptDimUp, "<>",  "<>", _kDimDelta, _kDimNone);
		//dimBeam.setDeltaOnTop(TRUE);
		dimBeamUp.transformBy(ms2ps);
		dp.draw(dimBeamUp);
	}
	
	if (ptDimDown.length()>1)
	{
		DimLine dlBmDown(ptDimDown[0]- vy*dDimOff, vx, vy);
		Dim dimBeamDown (dlBmDown, ptDimDown, "<>",  "<>", _kDimDelta, _kDimNone);
		//dimBeam.setDeltaOnTop(TRUE);
		dimBeamDown.transformBy(ms2ps);
		dp.draw(dimBeamDown);
	}

}








#End
#BeginThumbnail








#End
