#Version 7
#BeginDescription
v: 1.1 review the vectors of the logs  Date: 10/Oct/2006  Author: Alberto Jena (aj@hsb-cad.com)
v: 1.0 initial version  Date: 8/Oct/2006  Author: Alberto Jena (aj@hsb-cad.com)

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
Unit (1,"inch");

PropString strProfile(0, ExtrProfile().getAllEntryNames(), "Extrusion profile name");

PropDouble dDepth (0, U(1), T("Depth"));
PropDouble dLength (1, U(30), T("Total Length"));
PropDouble dOverHang (2, U(10), T("Overhang"));

double dWidth= U(4);
double dHeight= U(7.5);


/////////////////////////////////
if (_bOnInsert) 
{
	showDialogOnce();
	_Element.append(getElement("Select male element Log"));
	_Element.append(getElement("Select female element Log"));

	PrEntity ssE("Select the top roof plane if exist. Enter to skip",ERoofPlane());
	if (ssE.go()) { // let the prompt class do its job, only one run
		Entity ents[0];
		ents = ssE.set(); 
		for (int i=0; i<ents.length(); i++) {
			ERoofPlane roofpl = (ERoofPlane) ents[0];
			_Entity.append(roofpl);
		}
	}
	//_Map.setInt("bDoExecute", TRUE);
	return;
}

ERoofPlane roofPl[0];
if (_Entity.length()>2)
{
	ERoofPlane roofPlaneTop = (ERoofPlane)_Entity[2];
	if (!roofPlaneTop.bIsValid())
	{
		return;
	}
	else
	{
		roofPl.append(roofPlaneTop);
	}
}

if(_Element.length()!=2)
{
	reportMessage("\n Wrong number of elelemts");
	eraseInstance();
	return;
}

ElementWallSF elMale = (ElementWallSF) _Element[0];
ElementWallSF elFemale = (ElementWallSF) _Element[1];
if (!elMale.bIsValid() || !elFemale.bIsValid()) { 
	eraseInstance();
	return;
}

/////////////////////////////////

if(_Element.length()!=2)
{
	reportMessage("\n Wrong number of elelemts");
	eraseInstance();
	return;
}

/*
int bDoExecute=FALSE;
if (_bOnElementConstructed)
{
	bDoExecute= TRUE;
}
else
{
	if (_Map.hasInt("bDoExecute"))
	{
		bDoExecute=TRUE;
		_Map=Map();
	}
}

if (!bDoExecute)
	return;
*/

int arNZone[]={-5,-4,-3,-2,-1,1,2,3,4,5};
int nZoneMale=0;
int nZoneFemale=0;

for (int i=0; i<arNZone.length(); i++)
{
	ElemZone elZoneMale=elMale.zone(arNZone[i]);
	if (elZoneMale.code()=="HSB-PL14")
	{
		nZoneMale=arNZone[i];
	}
	ElemZone elZoneFemale=elFemale.zone(arNZone[i]);
	if (elZoneFemale.code()=="HSB-PL14")
		nZoneFemale=arNZone[i];
}

ElemZone elZM=elMale.zone(nZoneMale);
ElemZone elZF=elFemale.zone(nZoneFemale);

CoordSys csZM=elZM.coordSys();
Vector3d vxM=csZM.vecX();
Vector3d vyM=csZM.vecY();
Vector3d vzM=csZM.vecZ();
Point3d ptZoMale=csZM.ptOrg();

CoordSys csZF=elZF.coordSys();
Vector3d vxF=csZF.vecX();
Vector3d vyF=csZF.vecY();
Vector3d vzF=csZF.vecZ();
Point3d ptZoFemale=csZF.ptOrg();

Line lnMale (ptZoMale, vxM);
Line lnFemale (ptZoFemale, vxF);

_Pt0=lnMale.closestPointTo(lnFemale);
_Pt0.vis(1);

PLine plMale=elMale.plOutlineWall();
PLine plFemale=elFemale.plOutlineWall();

Point3d ptBaseMale=plMale.closestPointTo(_Pt0);
Point3d ptBaseFemale=plFemale.closestPointTo(_Pt0);
ptBaseMale=lnMale.closestPointTo(ptBaseMale);
ptBaseFemale=lnFemale.closestPointTo(ptBaseFemale);

ptBaseMale.vis(3);
ptBaseFemale.vis(3);

Line Ln1 (ptBaseMale, vxM);
Line Ln2 (ptBaseFemale, vxF);
Point3d ptCut = Ln1.closestPointTo(Ln2);
ptCut.vis(2);

Vector3d vecXM=ptCut-ptBaseMale;
vecXM.normalize();
vecXM.vis(_Pt0,1);
if (vxM.dotProduct(vecXM)<0)
	vxM=-vxM;
	
Vector3d vecXF=ptBaseFemale-ptCut;
vecXF.normalize();
vecXF.vis(_Pt0,1);
if (vxF.dotProduct(vecXF)<0)
	vxF=-vxF;


Point3d ptCreateMale[0];
Point3d ptCreateFemale[0];

//BeamCut bcBeamsMale (ptCut-vxM*(dLength-dOverHang), vxM, vyM, vzM, U(200), U(300), U(20), 1, 0, 1);
Cut ctMale(ptCut-vxM*(dLength-dOverHang), vxM);
//BeamCut bcBeamsFemale (ptCut+vxF*(dLength-dOverHang), -vxF, vyF, vzF, U(200), U(300), U(20), 1, 0, 1);
Cut ctFemale(ptCut+vxF*(dLength-dOverHang), -vxF);


if (nZoneMale!=0)
{
	Body bd (ptBaseMale, vxM, vyM, vzM, U(3), U(200), U(3), 0, 1, 0);
	GenBeam gbToBeProf[]=elMale.genBeam(nZoneMale);
	Beam bmToBeProf[0];
	for (int i=0; i<gbToBeProf.length(); i++)
	{
		Beam bm= (Beam) gbToBeProf[i];
		if (bm.bIsValid())
			bmToBeProf.append(bm);
	}
	Beam bmMaleValid1[0];
	for (int i=0; i<bmToBeProf.length(); i++)
		if (bmToBeProf[i].envelopeBody(TRUE, TRUE).hasIntersection(bd))
			bmMaleValid1.append(bmToBeProf[i]);
	Beam bmMaleValid[]=vyM.filterBeamsPerpendicularSort(bmMaleValid1);
	for (int i=0; i<bmMaleValid.length(); i+=2)
	{
		ptCreateMale.append(Line(bmMaleValid[i].ptCen(), vxM).closestPointTo(ptCut));
		//bmMaleValid[i].addToolStatic(bcBeamsMale);
		bmMaleValid[i].addToolStatic(ctMale, 1);

	}

}

if (nZoneFemale!=0)
{
	Body bd (ptBaseFemale, vxM, vyM, vzM, U(3), U(200), U(3), 0, 1, 0);
	GenBeam gbToBeProf[]=elFemale.genBeam(nZoneFemale);
	Beam bmToBeProf[0];
	for (int i=0; i<gbToBeProf.length(); i++)
	{
		Beam bm= (Beam) gbToBeProf[i];
		if (bm.bIsValid())
			bmToBeProf.append(bm);
	}
	Beam bmMaleValid1[0];
	for (int i=0; i<bmToBeProf.length(); i++)
		if (bmToBeProf[i].envelopeBody(TRUE, TRUE).hasIntersection(bd))
			bmMaleValid1.append(bmToBeProf[i]);
	Beam bmMaleValid[]=vyF.filterBeamsPerpendicularSort(bmMaleValid1);
	for (int i=1; i<bmMaleValid.length(); i+=2)
	{
		ptCreateFemale.append(Line(bmMaleValid[i].ptCen(), vxF).closestPointTo(ptCut));
		//bmMaleValid[i].addToolStatic(bcBeamsFemale);
		bmMaleValid[i].addToolStatic(ctFemale, 1);
	}
	
}

Beam bmCreatedMale[0];
Beam bmCreatedFemale[0];
Line lnVer(ptCut, vyM);
ptCreateMale = lnVer.projectPoints(ptCreateMale);
ptCreateFemale = lnVer.projectPoints(ptCreateFemale);

for (int i=0; i<ptCreateFemale.length(); i++)
		ptCreateFemale[i].vis(i+3);
		
for (int i=0; i<ptCreateMale.length(); i++)
		ptCreateMale[i].vis(i+3);

for (int i=0; i<ptCreateMale.length(); i++)
{
	Beam bmLogMale;
	int flag=1;
	if (vxM.dotProduct(elMale.vecX())<0)
		flag=-1;
	bmLogMale.dbCreate (ptCreateMale[i]-vzM*dDepth-vxM*(dLength-dOverHang), elMale.vecX(), vzM, vyM, dLength, dWidth, dHeight, flag, 1, 0);
	bmLogMale.setExtrProfile(strProfile);
	bmLogMale.setColor(32);
	bmCreatedMale.append(bmLogMale);
	bmLogMale.assignToElementGroup(elMale,TRUE,nZoneMale,'E');
}

for (int i=0; i<ptCreateFemale.length(); i++)
{
	int flag=1;
	if (vxF.dotProduct(elFemale.vecX())>0)
		flag=-1;
	Beam bmLogMale;
	bmLogMale.dbCreate (ptCreateFemale[i]-vzF*dDepth+vxF*(dLength-dOverHang), elFemale.vecX(), vzF, vyF, dLength, dWidth, dHeight, flag, 1, 0);
	bmLogMale.setExtrProfile(strProfile);
	bmLogMale.setColor(32);
	bmCreatedFemale.append(bmLogMale);
	bmLogMale.assignToElementGroup(elFemale,TRUE,nZoneFemale,'E');
}

BeamCut bcMale (ptCut, -vxM, vyM, -vzM, U(200), U(300), U(20), 1, 0, 1);
BeamCut bcFemale (ptCut, vxF, vyF, -vzF, U(200), U(300), U(20), 1, 0, 1);

for (int i=0; i<bmCreatedMale.length(); i++)
	bmCreatedMale[i].addToolStatic(bcMale);
for (int i=0; i<bmCreatedFemale.length(); i++)
	bmCreatedFemale[i].addToolStatic(bcFemale);

if (roofPl.length()>0)
{
	CoordSys csRf=roofPl[0].coordSys();
	Vector3d vxR=csRf.vecX();
	Vector3d vyR=csRf.vecY();
	Vector3d vzR=csRf.vecZ();
	Point3d ptRoofTop=csRf.ptOrg();

	//PLine plRoof=roofPl.plEnvelope();
	BeamCut bcRoofTop (ptRoofTop, vxR, vyR, vzR, U(500), U(500), U(100), 0, 0, 1);
	bcRoofTop.cuttingBody().vis();
	
	Beam bmToCut[]=bcRoofTop.cuttingBody().filterGenBeamsIntersect(bmCreatedMale);
	for (int i=0; i<bmToCut.length(); i++)
		bmToCut[i].addToolStatic(bcRoofTop);
		
	bmToCut.setLength(0);
	bmToCut=bcRoofTop.cuttingBody().filterGenBeamsIntersect(bmCreatedFemale);
	for (int i=0; i<bmToCut.length(); i++)
		bmToCut[i].addToolStatic(bcRoofTop);


	
}

eraseInstance();
return;



#End
#BeginThumbnail


#End
