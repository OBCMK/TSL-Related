#Version 7
#BeginDescription


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
// v: 1.0 Initial version  Date: 14/Jun/2007  Author: Alberto Jena (aj@hsb-cad.com)
// v: 1.1 Dimesnion extreme points  Date: 18/Dec/2007  Author: Anno Sportel (as@hsb-cad.com)
// v: 1.2 Only draw dimLine if needed  Date: 18/Dec/2007  Author: Anno Sportel (as@hsb-cad.com)

Unit(1,"mm"); // script uses mm

//Properties

PropDouble dDimOff(0,U(300),T("|Offset|"));

PropString sDimLayout(0,_DimStyles,T("|Dimension Style|"));

if (_bOnInsert) {
	Viewport vp = getViewport(T("|Select a viewport|")); // select viewport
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
CoordSys cs = el.coordSys();

//Vectors in model space
Vector3d vx = cs.vecX();
Vector3d vy = cs.vecY();
Vector3d vz = cs.vecZ();

_Pt0=cs.ptOrg();

Display dp(-1);
dp.dimStyle(sDimLayout);

int nZone=vp.activeZoneIndex();

Sheet shAll[]=el.sheet(nZone);

for (int i=0; i<shAll.length(); i++)
{
	Point3d ptOrg=shAll[i].ptCen();
	int nAngle=FALSE;
	PLine plSheet=shAll[i].plEnvelope();
	
	Point3d ptExtSh[]=plSheet.vertexPoints(TRUE);
	
	//Find the Angle segment of the sheet
	Point3d ptAngled[0];
	for (int i=0; i<ptExtSh.length(); i++)
	{
		int iN = i==ptExtSh.length()-1 ? 0 : i+1;
		
		if (!((ptExtSh[i]-ptExtSh[iN]).isParallelTo(vx) || (ptExtSh[i]-ptExtSh[iN]).isParallelTo(vy)))
		{
			nAngle=TRUE;
			ptAngled.append(ptExtSh[i]);
			ptAngled.append(ptExtSh[iN]);
		}
	}
	if (nAngle==TRUE && ptAngled.length()==2)	
	{
		Point3d ptLeft;
		double dLeft=0;
		Point3d ptRight;
		double dRight=0;
		Point3d ptTop;
		double dTop=0;
		Point3d ptBot;
		double dBot=0;
		
		for (int j=0; j<ptExtSh.length(); j++)
		{
			if (vx.dotProduct(ptExtSh[j]-ptOrg)>dRight)
			{
				ptRight=ptExtSh[j];
				dRight=vx.dotProduct(ptExtSh[j]-ptOrg);
			}
			if (vx.dotProduct(ptExtSh[j]-ptOrg)<dLeft)
			{
				ptLeft=ptExtSh[j];
				dLeft=vx.dotProduct(ptExtSh[j]-ptOrg);
			}
			if (vy.dotProduct(ptExtSh[j]-ptOrg)<dBot)
			{
				ptBot=ptExtSh[j];
				dBot=vy.dotProduct(ptExtSh[j]-ptOrg);
			}
		}
		
		Vector3d vecXCut=ptAngled[1]-ptAngled[0];
		vecXCut.normalize();
		if (vy.dotProduct(vecXCut)<0)
		{
			vecXCut=-vecXCut;
			ptAngled.swap(0, 1);
		}
		
		Line lnLeft (ptLeft, vy);
		Line lnRight (ptRight, vy);
		Line lnAngle (ptAngled[0], vecXCut);
		
		Point3d ptCutUp=lnRight.closestPointTo(lnAngle);
		Point3d ptCutDown=lnLeft.closestPointTo(lnAngle);
		
		if (vy.dotProduct(ptCutUp-ptCutDown)<0)
		{
			Point3d ptAux=ptCutUp;
			ptCutUp=ptCutDown;
			ptCutDown=ptAux;
		}
		
		Vector3d vecOffset=vx;
		if (vx.dotProduct(vecXCut)<0)
			vecOffset=-vecOffset;
		
		double dA=abs(vy.dotProduct(ptBot-ptCutUp));
		double dB=abs(vy.dotProduct(ptBot-ptCutDown));
		
		Point3d ptDim=ptCutUp+vecOffset*dDimOff;
		Point3d ptToDimTmp[0];
		
		Line lnDim (ptDim, vy);
		
		ptToDimTmp.append(ptCutUp);
		ptToDimTmp.append(ptCutDown);
		ptToDimTmp.append(ptExtSh);
		
		ptToDimTmp=lnDim.orderPoints(ptToDimTmp);
		ptToDimTmp=lnDim.projectPoints(ptToDimTmp);
		
		Point3d ptToDim[0];
		double dLength;
		if( ptToDimTmp.length() > 1 ){
			Point3d ptA = ptToDimTmp[0];
			Point3d ptB = ptToDimTmp[ptToDimTmp.length() - 1];
			ptToDim.append(ptA);
			ptToDim.append(ptB);
			dLength = (Vector3d(ptA - ptB)).length();
		}
		else{
			continue;
		}

		DimLine dlSh(ptDim, vy, -vx);
		Dim dimSh (dlSh, ptToDim, "<>",  "<>", _kDimDelta, _kDimNone);
		//dimBeam.setDeltaOnTop(TRUE);
		dimSh.transformBy(ms2ps);
double d=shAll[i].solidLength();
		if( (dLength+U(5))<U(4200) && (dLength - shAll[i].solidLength()) > U(1) )
			dp.draw(dimSh);
		
		ptCutUp.transformBy(ms2ps);
		ptCutUp.vis(1);
		ptCutDown.transformBy(ms2ps);
		ptCutDown.vis(2);
	/*		ptRight.transformBy(ms2ps);
		ptRight.vis(3);
		ptLeft.transformBy(ms2ps);
		ptLeft.vis(3);
		*/
	}
}

#End
#BeginThumbnail


#End
