#Version 8
#BeginDescription
V: 1.3, Author: Roberto Hallo, rh@hsb-cad.com; Date: 2008/Jan/24

V: 1.2, Author: Roberto Hallo, rh@hsb-cad.com; Date: 2007/Jul/27
V: 1.1, Author: Roberto Hallo, rh@hsb-cad.com; Date: 2007/Jul/26
V: 1.0, Author: Roberto Hallo, rh@hsb-cad.com; Date: 2007/Jul/24



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
//Units
U(1,"mm");

PropDouble dDimOff(0,U(300),T("Offset dimension lines"));

PropString sDimLayout(0,_DimStyles,T("Dimension layout"));

String arTextDir[]={T("None"),T("Parallel"),T("Perpendicular")};
int arITextDir[]={_kDimNone,_kDimPar, _kDimPerp};

PropString strTextDirD(1,arTextDir,T("Delta text direction"));
int nTextDirD = arITextDir[arTextDir.find(strTextDirD,0)];

PropString strTextDirC(2,arTextDir,T("Cumm text direction"),1);
int nTextDirC = arITextDir[arTextDir.find(strTextDirC,1)];

String strYesNo [] = {T("Yes"),T("No")};
PropString strTopBot (3,strYesNo,T("Show Delta and Cumm on Top"));
int nYesNo = strYesNo.find(strTopBot );


//bOnInsert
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
Beam arBm [] = el.beam();
Group group=el.elementGroup();
Grid gr = group.grid();

if (!gr.bIsValid()){
	reportMessage("\n"+T("No Valid grid found"));
	return
}

_Pt0=vp.coordSys().ptOrg();

//Vectors in model space
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();

Point3d ptToDim [0];

// make up a dimline
	DimLine lnDim (_Pt0, vx, -vz);


/*
PlaneProfile ppShape=el.profBrutto(0);
PLine plElementAll[]=ppShape.allRings();

if (plElementAll.length()<=0)
	return;

PLine plElement=plElementAll[0];
//plElement.transformBy(ms2ps);
//plElement.vis(5);

Line lnVx (el.ptOrg()-vz*el.dBeamWidth(), vx);

Point3d ptElVert [] = plElement.vertexPoints(TRUE);

ptElVert= lnVx.projectPoints(ptElVert);
ptElVert= lnVx.orderPoints(ptElVert);
*/

Line lnVx (el.ptOrg()-vz*el.dBeamWidth(), vx);

Line lnMs (el.ptOrg(), vx);

Beam arBeams[] = el.beam(); // collect all beams
Beam arRef[] = vx.filterBeamsPerpendicularSort(arBeams);
if (arRef.length()>0) { // at least one beam in the array
  Beam arLeft[1]; // constuct array with 1 elem
  arLeft[0] = arRef[0]; // take first beam
  ptToDim.append(lnDim.collectDimPoints(arLeft,_kLeft));
  Beam arRight[1]; // constuct array with 1 elem
  arRight[0] = arRef[arRef.length()-1]; // take last beam
  ptToDim.append(lnDim.collectDimPoints(arRight,_kRight));
}
else { // did not find any beam as a reference
  ptToDim.append(el.ptOrg()); // append origin of element as reference point
}


//Add First Point to Dim
//ptToDim.append(ptElVert[0]);
//ptToDim.append(ptElVert[ptElVert.length()-1]);
/*
for(int i = 0; i<ptToDim.length(); i++)
{
	Point3d pt = ptToDim[i];
	pt.transformBy(ms2ps);
	pt.vis();
}
*/

//Wall openings
Opening op [] = el.opening();


Point3d ptOp [0];

for(int i = 0; i<op.length(); i++ )
{
	PLine plop = op[i].plShape();
	Body bdOp (plop, vz,1);
	Point3d ptVert [] = bdOp.extremeVertices(vx);
		
	ptOp.append(ptVert[0]);
	ptOp.append(ptVert[ptVert.length()-1]);
	
	ptOp= lnVx.projectPoints(ptOp);
	ptOp= lnVx.orderPoints(ptOp);
	
	ptToDim.append(ptVert[0]);
	ptToDim.append(ptVert[ptVert.length()-1]);
	
}

	ptToDim = lnVx.projectPoints(ptToDim);
	ptToDim = lnVx.orderPoints(ptToDim);
	
	Point3d ptLast = ptToDim[ptToDim.length()-1];
	
//The Grid
for(int i = 0; i<ptOp.length(); i++)
{
	//Left
	Vector3d vecSenL ((el.ptOrg() - vx*U(5000) )- ptOp[i]);
	LineSeg lnSegL (el.ptOrg() + vecSenL*U(5000), ptOp[i] );
	Point3d ptGridL [] = gr.intersectPoints(lnSegL, vecSenL);
	
	//Right
	Vector3d vecSenR ((ptLast+ vx*U(5000)) - ptOp[i+1]);
	LineSeg lnSegR (ptLast + vecSenR *U(5000), ptOp[i+1]);
	Point3d ptGridR [] = gr.intersectPoints(lnSegR, vecSenR);
	
	//Check if wall has belong to the grid
	if(ptGridL.length() <1 || ptGridR.length() <1)
	{
		reportMessage("\n"+T("The wall doesn't belong to a grid"));
		return;
	}
	else
	{
		ptToDim.append(ptGridL [0]);
		ptToDim.append(ptGridR [0]);
	}
	
	i++;
	
}

	ptToDim = lnVx.projectPoints(ptToDim);
	ptToDim = lnVx.orderPoints(ptToDim);
/*
	for(int i = 0; i<ptToDim.length(); i++)
	{
	Point3d pt = ptToDim[i];
	pt.transformBy(ms2ps);
	pt.vis();
	}
*/
	
Display dp(-1);
dp.dimStyle(sDimLayout); // dimstyle was adjusted for display in paper space, sets textHeight
	
	// make up a dimline
	DimLine dlDim (ptToDim[0] - vz * dDimOff, vx, -vz);
	
	// dimline
	Dim dim(dlDim ,ptToDim ,"<>","<>",nTextDirD,nTextDirC);
	dim.setDeltaOnTop(TRUE);
	
	if(nYesNo) dim.setDeltaOnTop(FALSE);

	dim.transformBy(ms2ps);
	dp.draw(dim);



#End
#BeginThumbnail




#End
