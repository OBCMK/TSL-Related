#Version 8
#BeginDescription
This TSL allow the user to dimension an element in a viewport using the sheets on the active zone. 

v: 1.0 first release  Date: 7/Nov/2006  Author: Alberto Jena (aj@hsb-cad.com)

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 2
#KeyWords 
#BeginContents
Unit(1,"mm"); // script uses mm

//Used to set the distance to the element.
PropDouble dDimOff(0,U(300),T("Offset dimension lines"));
PropDouble dDimOffBM(1,U(150),T("Dimension offset to Beams"));
PropDouble dDimOffDig(2,U(1),T("Offset dimension Diagonal"));

PropString sDimLayout(0,_DimStyles,T("Dimension Style"));

String sArYesNo[] = {T("No"), T("Yes")};
String sShortLong[] = {T("Long Side"), T("Short Side")};

PropString sYesNo (1,sArYesNo,T("Show Diagonal"),1);
int nYesNo = sArYesNo.find(sYesNo, 1);

PropString sDimLayoutBeam(2,_DimStyles,T("Dimension Style Beams"));

PropString sYesNoBm (3,sArYesNo,T("Show Beam Dim"),1);
int nYesNoBm = sArYesNo.find(sYesNoBm, 1);

PropString strShortLong (4,sShortLong,T("Dimension From"),0);
int bLongShort = sShortLong.find(strShortLong, 0);

PropString sYesNoAngle (5,sArYesNo,T("Dim Angle TopPlate"),0);
int nYesNoAngle = sArYesNo.find(sYesNoAngle, 0);

String sArTopBot[] = {T("Head Binder"), T("Top Plate")};
PropString sDimTopBot (6,sArTopBot,T("Diagonal Line TopPlate or HeadBinder "),0);
int nTopBot = sArTopBot.find(sDimTopBot, 0);

double dTolerance=100;

if (_bOnInsert) {
  Viewport vp = getViewport(T("Select a viewport.")); // select viewport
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

_Pt0=vp.coordSys().ptOrg();

int nZone=vp.activeZoneIndex();

Display dp(-1);
dp.dimStyle(sDimLayout); // dimstyle was adjusted for display in paper space, sets textHeight

Display dpBeam(-1);
dpBeam.dimStyle(sDimLayoutBeam);

//Vectors in model space
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();

//Vectors in paper space
Vector3d vxps = _XW;//vx; vxps.transformBy(ms2ps);
Vector3d vyps = _YW;//vy; vyps.transformBy(ms2ps);
Vector3d vzps = _ZW;//vz; vzps.transformBy(ms2ps);

Sheet arBm[] = el.sheet(nZone);
if (arBm.length()<=0)
	return;

	Plane pn(el.ptOrg(), vz);

// get PP
	PlaneProfile pp(pn);
	PlaneProfile ppContour(pn);
	PlaneProfile ppAllBm[0];
			
	for (int i = 0 ; i < arBm.length(); i++){
		Body bd=arBm[i].realBody();
		PlaneProfile ppBm(pn);
		PlaneProfile ppBmContour(ppBm);
		ppBm = bd.shadowProfile(pn);
		ppAllBm.append(ppBm);
		ppBmContour= bd.shadowProfile(pn);
		ppBmContour.shrink(-U(5));
		ppContour.unionWith(ppBmContour);
		}
		
		ppContour.shrink(U(5));
		//ppContour.vis(3);
		
// find outer contour
	PLine plContour, plAllContour[0];
	plAllContour = ppContour.allRings();
	
	for (int i = 0 ; i < plAllContour.length(); i++)
		if (plAllContour[i].area() > plContour.area())
			plContour = plAllContour[i];
	
	ppContour = PlaneProfile(plContour);
	ppContour.vis(3);	
		

PLine plElement=plContour;

PLine plAux=plElement;
plAux.transformBy (ms2ps);
plAux.vis(3);

//Calculate top beam

double dBottomPlateW = el.dBeamHeight(); // default value

Point3d ptTop;

int nMinMaxSet = FALSE;


//Calculate extreme points in vx and vy direction. Only zone 0.
Point3d ptMaxX, ptMinX;
Point3d ptMaxY, ptMinY;
double dMaxX, dMinX;
double dMaxY, dMinY;
int nXSet = FALSE;
int nYSet = FALSE;
for(int i=0; i<arBm.length(); i++){
  Body bd = arBm[i].realBody();
  Point3d arPt[] = bd.allVertices();

  for(int j=0; j<arPt.length(); j++){
    double dDistY = vy.dotProduct(arPt[j] - el.ptOrg());
    if( !nYSet ){
      nYSet = TRUE;
      dMaxY = dDistY;
      dMinY = dDistY;
    }
    else{
      if( (dDistY - dMaxY) > U(0.1) ){
        dMaxY = dDistY;
      }
      else if( (dMinY - dDistY) > U(0.1) ){
        dMinY = dDistY;
      }
    }
    
    //exclude beams with specified beamcode in calculation in el.vecX() direction. (OPM)
    double dDistX = vx.dotProduct(arPt[j] - el.ptOrg());
    if( !nXSet ){
      nXSet = TRUE;
      dMaxX = dDistX;
      dMinX = dDistX;
    }
    else{
      if( (dDistX - dMaxX) > U(0.1) ){
        dMaxX = dDistX;
      }
      else if( (dMinX - dDistX) > U(0.1) ){
        dMinX = dDistX;
      }
    }    
  }
}

ptMaxX = el.ptOrg() + vx * dMaxX + vy * dMinY;
ptMinX = el.ptOrg() + vx * dMinX + vy * dMinY;
ptMaxY = el.ptOrg() + vy * dMaxY + vx * dMinX;
ptMinY = el.ptOrg() + vy * dMinY + vx * dMinX;
//extreme points calculated

Point3d p1 = ptMinX ; p1.transformBy(ms2ps); //p1.vis(3);
Point3d p2 = ptMaxX ; p2.transformBy(ms2ps); //p2.vis(3);
Point3d p3 = ptMaxY ; p3.transformBy(ms2ps); //p3.vis(3);
Point3d p4 = ptMinY ; p4.transformBy(ms2ps); //p4.vis(3);


//Line to order points
Line lnMsX(el.ptOrg() + vy * dMaxY, vx);
Line lnHorTop (ptMaxY, vx);
Line lnHorBottom (ptMinY, vx);
Line lnVerLeft (ptMinX, vy);
Line lnVerRight (ptMaxX, vy);


Point3d ptExtEle[]=plElement.vertexPoints(TRUE);

for (int i=0; i<ptExtEle.length()-1; i++)
	for (int j=i+1; j<ptExtEle.length(); j++)
	{
		if ((ptExtEle[i]-ptExtEle[j]).length() < U(5))
		{
			ptExtEle.removeAt(i);
			i--;
			break;
		}
	}

double dMinEl=0;
for (int i=0; i<ptExtEle.length(); i++)
{
	if (abs(vy.dotProduct(ptExtEle[i]-ptMinY))>dMinEl)
	{
		dMinEl=abs(vy.dotProduct(ptExtEle[i]-ptMinY));
		ptTop = ptExtEle[i];
	}
}

for (int i=0; i<ptExtEle.length(); i++)
{
	int j=i+1;
	if (i==ptExtEle.length()-1)
	{
		j=0;
	}
	if ((ptExtEle[i]-ptExtEle[j]).length()<dTolerance)
	{
		if (abs(vx.dotProduct(ptMaxX-ptExtEle[i]))<abs(vx.dotProduct(ptMinX-ptExtEle[i])))
		{
			if (j==0)
			{
				ptExtEle.removeAt(i);
				ptExtEle.removeAt(j);
			}
			else
			{
				ptExtEle.removeAt(j);
				ptExtEle.removeAt(i);
			}
			ptExtEle.append(ptMaxX);
		}
		else
		{
			if (j==0)
			{
				ptExtEle.removeAt(i);
				ptExtEle.removeAt(j);
			}
			else
			{
				ptExtEle.removeAt(j);
				ptExtEle.removeAt(i);
			}
			ptExtEle.append(ptMinX);
		}
	}
}

////////////////////////////////////////////////////////////
Point3d ptUp[0];
Point3d ptDown[0];
Point3d ptLeft[0];
Point3d ptRight[0];
Vector3d vecAngle[0];
int nAngle=FALSE;
	ptUp.setLength(0);
	ptDown.setLength(0);
	ptLeft.setLength(0);
	ptRight.setLength(0);

	Point3d ptCenter;
	ptCenter.setToAverage(ptExtEle);
	
	Point3d ptReference;//this point is to take the dim points that are uper to this
	ptReference=ptMinY+vy*U(10);
	
	//ptUp.append(ptMinX);

	/*for (int i=0; i<ptExtEle.length(); i++)
	{
		if (vx.dotProduct(ptCenter-ptExtEle[i])>0)
		{
			ptLeft.append(ptExtEle[i]);
		}
		else
		{
			ptRight.append(ptExtEle[i]);
		}
		if (vy.dotProduct(ptReference-ptExtEle[i])<0)
		{
			ptUp.append(ptExtEle[i]);
		}
		else
		{
			ptDown.append(ptExtEle[i]);
		}
	}*/
	
	ptLeft.append(ptMinY);
	ptRight.append(ptMinY);
	ptLeft.append(ptMaxY);
	ptRight.append(ptMaxY);
	
	ptUp.append(ptMinX);
	ptUp.append(ptMaxX);
	ptDown.append(ptMinX);
	ptDown.append(ptMaxX);
	
	ptUp= lnHorTop.projectPoints(ptUp);
	ptUp= lnHorTop.orderPoints(ptUp, U(0.5));

	ptDown= lnHorBottom.projectPoints(ptDown);
	ptDown= lnHorBottom.orderPoints(ptDown, U(0.5));

	
	ptLeft= lnVerLeft.projectPoints(ptLeft);
	ptLeft= lnVerLeft.orderPoints(ptLeft, U(0.5));
	
	ptRight= lnVerRight.projectPoints(ptRight);
	ptRight= lnVerRight.orderPoints(ptRight, U(0.5));

	
	double dTopH=0;

	Point3d ptHeadBinder=ptMinY;
	//ptUp.append(ptMaxX);
	Beam arBmUp[0];
	Beam bmHeadBinder[0];
	
	Point3d ptAux=ptHeadBinder;
	ptAux.transformBy(ms2ps);
	//ptAux.vis(2);
	
	ptLeft.append(ptHeadBinder);
	ptRight.append(ptHeadBinder);

	ptLeft= lnVerLeft.projectPoints(ptLeft);
	ptLeft= lnVerLeft.orderPoints(ptLeft, U(0.5));
	
	ptRight= lnVerRight.projectPoints(ptRight);
	ptRight= lnVerRight.orderPoints(ptRight, U(0.5));
	
	
	//Angled Dimension
	Point3d ptAngled[0];
	for (int i=0; i<ptExtEle.length(); i++)
	{
		int iN = i==ptExtEle.length()-1 ? 0 : i+1;
		
		if (!((ptExtEle[i]-ptExtEle[iN]).isParallelTo(vx) || (ptExtEle[i]-ptExtEle[iN]).isParallelTo(vy)))
		{
			nAngle=TRUE;
			Point3d ptAux1=ptExtEle[i];
			ptAux1.transformBy(ms2ps);
			//ptAux1.vis(1);
			Point3d ptAux2=ptExtEle[iN];
			ptAux2.transformBy(ms2ps);
			//ptAux2.vis(3);
			ptAngled.append(ptExtEle[i]);
			ptAngled.append(ptExtEle[iN]);
		}
	}

	for (int i=0; i<ptAngled.length()-1; i+=2)
	{
		Point3d ptDim[0];
		ptDim.append(ptAngled[i]);
		ptDim.append(ptAngled[i+1]);
		Vector3d vecLine (ptAngled[i]-ptAngled[i+1]);
		vecLine.normalize();
		vecAngle.append(vecLine);
		if (vecLine.dotProduct(vy)>0)
			vecLine=-vecLine;
		Vector3d vecDir1 (vz.crossProduct(vecLine));
		if (vecDir1.dotProduct(vy)<0)
		{
			vecDir1=-vecDir1;
			vecLine=-vecLine;
		}
		DimLine dlAngled(ptAngled[i]+ vecDir1 * dDimOff, vecLine, vecDir1);
		// dimline
		Dim dimAngled (dlAngled, ptDim, "<>",  "<>", _kDimDelta, _kDimNone);
		dimAngled.setDeltaOnTop(TRUE);
	
		dimAngled.transformBy(ms2ps);
		dp.draw(dimAngled);
	}
	
	// create the dim
	
	// make up a dimline
	DimLine dlUp(ptMaxY +vy * dDimOff, vx, vy);
	DimLine dlDown(ptMinY-vy * dDimOff, vx, vy);
	DimLine dlLeft(ptMinX - vx * dDimOff, vy, -vx);
	DimLine dlRight(ptMaxX + vx * dDimOff, vy, -vx);
	
	// dimline
	Dim dimUp (dlUp, ptUp, "<>",  "<>", _kDimDelta, _kDimNone);
	dimUp.setDeltaOnTop(TRUE);
	Dim dimDown (dlDown, ptDown, "<>",  "<>", _kDimDelta, _kDimNone);
	dimDown.setDeltaOnTop(FALSE);
	Dim dimLeft (dlLeft, ptLeft, "<>",  "<>", _kDimDelta, _kDimNone);
	dimLeft.setDeltaOnTop(TRUE);
	Dim dimRight (dlRight, ptRight, "<>",  "<>" , _kDimDelta, _kDimNone);
	dimRight.setDeltaOnTop(FALSE);


	

	dimUp.transformBy(ms2ps);
	dimDown.transformBy(ms2ps);
	dimLeft.transformBy(ms2ps);
	dimRight.transformBy(ms2ps);

	// draw the display of the dim
	if (ptDown.length()>1)
		dp.draw(dimDown);
		
	if (ptUp.length()>1)
		dp.draw(dimUp);
	
	if (ptLeft.length()>1)
		dp.draw(dimLeft);
	if (ptRight.length()>1)
		dp.draw(dimRight);
		
//////////////////Diagonal
	Point3d ptStart1,ptStart2,ptEnd1,ptEnd2;
	double dDistance1, dDistance2;
	PLine plDiag1, plDiag2;

	if(ptExtEle.length()>2){//If element is not a triangle
		for(int j=0; j<ptExtEle.length();j++){
			for(int k=0; k<ptExtEle.length();k++){
				if((ptExtEle[j]-ptExtEle[k]).length()>dDistance1
				&&k!=j
				&&(k-j)!=1
				&&(j-k)!=1)
				{
					dDistance1=(ptExtEle[j]-ptExtEle[k]).length();
					ptStart1=ptExtEle[j];
					ptEnd1=ptExtEle[k];
				}
					
			}
		}
	} 

//Show Diagonal
if (nYesNo)
{
	Point3d ptDimDiag[0];
	ptDimDiag.append(ptStart1);
	ptDimDiag.append(ptEnd1);
	
	Vector3d vecLine (ptStart1-ptEnd1);
	vecLine.normalize();
	if (vecLine.dotProduct(vy)>0)
		vecLine=-vecLine;
	Vector3d vecDir1 (vz.crossProduct(vecLine));
	if (vecDir1.dotProduct(vy)<0)
	{
		vecDir1=-vecDir1;
		vecLine=-vecLine;
	}
	
	// dimline
	DimLine dlDiag(ptStart1- vecDir1 * dDimOffDig, vecLine, vecDir1);
	Dim dimDiag (dlDiag, ptDimDiag, "<>",  "<>", _kDimDelta, _kDimNone);
	dimDiag.setDeltaOnTop(TRUE);
	dimDiag.transformBy(ms2ps);
	dp.draw(dimDiag);
}


////////////////////////////////////////////////////////////
ptCenter.transformBy(ms2ps);
//ptCenter.vis(3);
ptReference.transformBy(ms2ps);
//ptReference.vis(3);


//plElement.transformBy(ms2ps);
//dp.draw(plElement);

//Display dpTest(3);
//ppShape.transformBy(ms2ps);
//dpTest.draw(ppShape);
//ppShape.vis(1);


// Debug only
if(_bOnDebug){
  Beam arBm[] = el.beam(); // collect all beams
  Sheet arShs1[] = el.sheet(1);
  Sheet arShs6[] = el.sheet(-1);
  for(int i=0;i<arBm.length();i++){
    Body bd = arBm[i].realBody();
    bd.transformBy(ms2ps);
    dp.color(32);
    dp.draw(bd);
  }
  for(int i=0;i<arShs1.length();i++){
    Body bdSh1 = arShs1[i].realBody();
    bdSh1.transformBy(ms2ps);
    dp.color(2);
  //  dp.draw(bdSh1);
  }
  for(int i=0;i<arShs6.length();i++){
    Body bdSh6 = arShs6[i].realBody();
    bdSh6.transformBy(ms2ps);
    dp.color(5);
    dp.draw(bdSh6);
  }
  dp.color(1);
}





#End
#BeginThumbnail


#End
