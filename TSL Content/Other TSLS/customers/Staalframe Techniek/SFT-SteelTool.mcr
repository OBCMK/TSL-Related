#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@hsb-cad.com)
02.07.2010  -  version 1.5


#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 5
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Inserts a steeltool to a beam, beam <optional> connection
/// </summary>

/// <insert>
/// Insert is sdoen through the SFT-Connections tsl. This tsl can also be inserted as a single instance
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.05" date="02.07.2010"></version>

/// <history>
/// AJ - 1.00 - 17.05.2009	- Pilot version
/// AS - 1.04 - 16.06.2010	- Beamcodes are now also a ;-separated list
/// AS - 1.05 - 02.07.2010	- LIP_NOTCH is applied twice now.
/// </history>


Unit (1, "mm");

String sArBeamCode[] = {T("Male"), T("Female"), T("Both"), T("None")};

PropString sServiceHole (0, sArBeamCode, T("|Service Hole|"), 3);
PropString sWebNotch (1, sArBeamCode, T("|Web Notch|"), 3);
PropString sLipNotch (2, sArBeamCode, T("|Lip Notch|"), 3);
PropString sWebHole (3, sArBeamCode, T("|Web Hole|"), 3);
PropString sDimple (4, sArBeamCode, T("|Dimple|"), 3);
PropString sSwage (5, sArBeamCode, T("|Swage|"), 3);

//String sArHoleCode[] = {T("Service Hole"), T("Web Notch"), T("Lip Notch"), T("Web Hole"), T("Dimple"), T("Swage"), T("None")};
String sMachineCode[] = {"SERVICE_HOLE", "WEB", "LIP_CUT", "BOLT_HOLE", "DIMPLE", "SWAGE", "CRUCIFORM", "none"};
double dRad[] = {U(34.1), 0, 0, U(3.5), U(3), 0, 0};
int nLocation[] = {0, 0, 0, 3, 3, 0, 0};

int nHCodeMale[0];//0=ServiceHole  1=WebNotch  2=LipNotch  3=WebHole  4=Dimple  5=Swage
int nHCodeFemale[0];//0=ServiceHole  1=WebNotch  2=LipNotch  3=WebHole  4=Dimple  5=Swage
int nBmCode[0];//0=Vertical  1=Horizontal  2=Both


int nBmCode1 = sArBeamCode.find(sServiceHole, -1);
if (nBmCode1!=-1 && nBmCode1!=3)
{
	if (nBmCode1==0)
		nHCodeMale.append(0);
	else if (nBmCode1==1)
		nHCodeFemale.append(0);
	else if (nBmCode1==2)
	{
		nHCodeMale.append(0);
		nHCodeFemale.append(0);
	}
}

int nBmCode2 = sArBeamCode.find(sWebNotch, -1);
if (nBmCode2!=-1 && nBmCode2!=3)
{
	if (nBmCode2==0)
		nHCodeMale.append(1);
	else if (nBmCode2==1)
		nHCodeFemale.append(1);
	else if (nBmCode2==2)
	{
		nHCodeMale.append(1);
		nHCodeFemale.append(1);
	}
}

int nBmCode3 = sArBeamCode.find(sLipNotch, -1);
if (nBmCode3!=-1 && nBmCode3!=3)
{
	if (nBmCode3==0)
		nHCodeMale.append(2);
	else if (nBmCode3==1)
		nHCodeFemale.append(2);
	else if (nBmCode3==2)
	{
		nHCodeMale.append(2);
		nHCodeFemale.append(2);
	}
}
int nBmCode4 = sArBeamCode.find(sWebHole, -1);
if (nBmCode4!=-1 && nBmCode4!=3)
{
	if (nBmCode4==0)
		nHCodeMale.append(3);
	else if (nBmCode4==1)
		nHCodeFemale.append(3);
	else if (nBmCode4==2)
	{
		nHCodeMale.append(3);
		nHCodeFemale.append(3);
	}
}

int nBmCode5 = sArBeamCode.find(sDimple, -1);
if (nBmCode5!=-1 && nBmCode5!=3)
{
	if (nBmCode5==0)
		nHCodeMale.append(4);
	else if (nBmCode5==1)
		nHCodeFemale.append(4);
	else if (nBmCode5==2)
	{
		nHCodeMale.append(4);
		nHCodeFemale.append(4);
	}
}

int nBmCode6 = sArBeamCode.find(sSwage, -1);
if (nBmCode6!=-1 && nBmCode6!=3)
{
	if (nBmCode6==0)
		nHCodeMale.append(5);
	else if (nBmCode6==1)
		nHCodeFemale.append(5);
	else if (nBmCode6==2)
	{
		nHCodeMale.append(5);
		nHCodeFemale.append(5);
	}
}


/*

//PropString sHoleCode1 (0, sArHoleCode, T("|Hole Code 1|"), 0);
int nHCode1 = sArHoleCode.find(sHoleCode1, -1); nHCode.append(nHCode1);

//PropString sHoleCode2 (1, sArHoleCode, T("|Hole Code 2|"), 6);
int nHCode2 = sArHoleCode.find(sHoleCode2, -1); nHCode.append(nHCode2);

//PropString sHoleCode3 (2, sArHoleCode, T("|Hole Code 3|"), 6);
int nHCode3 = sArHoleCode.find(sHoleCode3, -1); nHCode.append(nHCode3);
*/

//Insert
if( _bOnInsert ){
	/*
	PrEntity ssE(T("Select a beam"),Beam());
	if( ssE.go() ) {
	_Beam = ssE.beamSet();
	}
	if (_Beam.length()>1)
	{
		reportMessage (T("More than 1 beams are not allow"));
	}*/
	
	Beam bm=getBeam(T("|Select the Male Beam|"));
	_Beam.append(bm);
	PrEntity ssE(T("|Select Female Beam or Enter to skip|"), Beam());
	Beam bmArr[0];
	if( ssE.go() ) {
		bmArr.append(ssE.beamSet());
	}
	if (_Beam.length()>2)
	{
		reportMessage(T("|Only one extra beam is allow|"));
		eraseInstance();
		return;
	}
	if (bmArr.length()>0)
	{
		_Beam.append(bmArr[0]);
	}
	
	_Pt0 = getPoint(T("Select the Tool Point"));
	showDialogOnce();
	return;
}

Display dp(1);

Element arEl[0];
String strElName[0];
int nQty[0];

String strSide="";

if (_Beam.length()>1)
{
	if(!(_Beam[0].envelopeBody(FALSE, TRUE).hasIntersection(_Beam[1].envelopeBody(FALSE, TRUE))))
	{
		reportMessage(T("|The Two beams doesn't have intersention|"));
	}
}


int bIsAssignedToElement = false;
for (int i=0; i<_Beam.length(); i++)
{
	int nHCode[0];
	if (i==0)
		nHCode=nHCodeMale;
	else
		nHCode=nHCodeFemale;
	
	Beam bm= _Beam[i];

	Element el = bm.element();
	if (!el.bIsValid()) return;
	if( !bIsAssignedToElement ){
		_ThisInst.assignToElementGroup(el, true, 0, 'T');
		bIsAssignedToElement = true;
	}

	CoordSys cs=el.coordSys();
	Vector3d vx=cs.vecX();
	Vector3d vy=cs.vecY();
	Vector3d vz=cs.vecZ();
	Point3d ptOrg=cs.ptOrg();

	String strName=el.code()+el.number();
	int aux=strElName.find(strName, -1);
	if (aux==-1)
	{
		strElName.append(strName);
		arEl.append(el);
		nQty.append(1);
	}
	else
		nQty[aux]++;
	
	
	Line lnY (bm.ptCen(), vy);
	//Body bdBm=bm.envelopeBody(TRUE, TRUE);
	Body bdBm=bm.realBody();
	
	Point3d ptExtreme[]=bdBm.extremeVertices(vy);
	Point3d ptExtremeX[]=bdBm.extremeVertices(bm.vecX());
	
	Point3d ptUp=ptExtreme[ptExtreme.length()-1]; ptUp.vis(1);
	
	Point3d ptLeft=ptExtremeX[0];
	Point3d ptRight=ptExtremeX[ptExtremeX.length()-1];
	double dLength=abs(bm.vecX().dotProduct(ptLeft-ptRight));
	
	Line lnBeam (bm.ptCen(), bm.vecX());
	_Pt0=lnBeam.closestPointTo(_Pt0);
	
	
	Point3d ptDown=ptExtreme[0];
	ptDown=lnY.closestPointTo(ptDown);
	double dHeight=abs(vy.dotProduct(ptUp-ptDown));

	Vector3d vecYBm=vz.crossProduct(bm.vecX());
	
	Line lnX (bm.ptCen(), vecYBm);
	Line lnZEl (bm.ptCen(), vz);
	
	Point3d ptBmInterior[]=bdBm.intersectPoints(lnZEl);
	for( int k=0;k<ptBmInterior.length();k++ )
		ptBmInterior[k].vis(k);
	
//	PlaneProfile ppBm = ExtrProfile(bm.extrProfile()).planeProfile();
//	ppBm.transformBy(vz*200);
//	ppBm.vis(1);
	
	double dInteriorWidth;
	if (ptBmInterior.length()==4)
		dInteriorWidth=abs(vz.dotProduct(ptBmInterior[1]-ptBmInterior[2]));
	Point3d ptSideBm[]=bdBm.intersectPoints(lnX);
	
	if (ptSideBm.length() ==0)return;
	
	Vector3d vecOrientation= ptSideBm[0]-bm.ptCen();
	vecOrientation.normalize();
	
	if (vx.dotProduct(vecOrientation)>0)
	{
		strSide="FB";
	}
	else
	{
		strSide="FT";
	}
	vecOrientation.vis(bm.ptCen(),2);
	Plane plFront (ptOrg, vz);
	Plane plBack (ptOrg-vz*bm.dD(vz), vz);
	Plane plWebSide (bm.ptCen()+vecOrientation*(bm.dD(vecOrientation)*0.5), vecOrientation);
	Plane plOpenSide (bm.ptCen()-vecOrientation*(bm.dD(vecOrientation)*0.5), vecOrientation);

	for (int i=0; i< nHCode.length(); i++)
	{
		int nIndex=nHCode[i];
		int nFlag=FALSE;
		String strFace;
		String strFace2;
		Vector3d vDrillDir;
		Vector3d vDrillDir2;
		Point3d ptDrill;
		Point3d ptDrill2;
		double dDepth=U(25);
		
		ptDrill=_Pt0;

		if (nLocation[nIndex]==0) // Web
		{
			ptDrill=ptDrill.projectPoint(plWebSide, 0);
			vDrillDir=vecOrientation;
			strFace="WE";
		}
		else if (nLocation[nIndex]==1) // Flange Arrow Side
		{
			ptDrill=ptDrill.projectPoint(plFront, 0);
			vDrillDir=-vz;
			strFace=strSide;
		}
		else if (nLocation[nIndex]==2) // Flange Oposite Side
		{
			ptDrill=ptDrill.projectPoint(plBack, 0);
			vDrillDir=vz;
			strFace=strSide;
		}
		else if (nLocation[nIndex]==3) //Flange Both
		{
			nFlag=TRUE;
			ptDrill=ptDrill.projectPoint(plFront, 0);
			vDrillDir=-vz;
			ptDrill2=ptDrill;
			strFace="FB";
				
			ptDrill2=ptDrill2.projectPoint(plBack, 0);
			vDrillDir2=vz;
			strFace2="FT";
		}

		vDrillDir.vis(ptDrill, 2);
		if (nIndex==0 || nIndex==3 || nIndex==4) // drills - Service Holes - Web Hole - Dimple
		{
			Drill drl (ptDrill-vDrillDir*U(5), vDrillDir, dDepth, dRad[nIndex]*0.5);
			drl.excludeMachineForCNC(_kAnyMachine);
			bm.addTool(drl);
			if (nFlag)
			{
				Drill drl1 (ptDrill2-vDrillDir2*U(5), vDrillDir2, dDepth, dRad[nIndex]*0.5);
				drl1.excludeMachineForCNC(_kAnyMachine);
				bm.addTool(drl1);
			}
		}
		else // Slots
		{
			Vector3d vecZCut=vDrillDir.crossProduct(bm.vecX());
			Vector3d vecZCut2=vDrillDir2.crossProduct(bm.vecX());
			BeamCut bc;
			BeamCut bc2;
			if (nIndex==1) //Web Notch
			{
				bc = BeamCut (ptDrill+vDrillDir*U(5), vDrillDir, bm.vecX(), vecZCut, U(28), U(48), U(dInteriorWidth-0.01), 0, 0, 0);
			}
			if (nIndex==2) //Lip Notch
			{
				ptDrill=ptDrill.projectPoint(plOpenSide, 0);
				bc = BeamCut (ptDrill+vDrillDir*U(5), vDrillDir, bm.vecX(), vecZCut, U(28), U(82.6), U(dInteriorWidth-0.01), 0, 0, 0);
			}
	
			bc.excludeMachineForCNC(_kAnyMachine);
			bm.addTool(bc);
			
			ptDrill.vis();
			if (nFlag)
			{
				bc2.excludeMachineForCNC(_kAnyMachine);
				bm.addTool(bc2);
			}
		}

		Vector3d vDraw =vDrillDir.crossProduct(vz);
		if( nIndex == 4 )
			vDraw =vDrillDir.crossProduct(vy);

		LineSeg ln1 (ptDrill+vDrillDir*U(10), ptDrill-vDrillDir*U(10));
		LineSeg ln2 (ptDrill+vDrillDir*U(10)+vDraw*U(2), ptDrill+vDrillDir*U(10)-vDraw*U(2));
		LineSeg ln3 (ptDrill-vDrillDir*U(10)+vDraw*U(2), ptDrill-vDrillDir*U(10)-vDraw*U(2));
		dp.draw(ln1);
		dp.draw(ln2);
		dp.draw(ln3);
		
		if( nIndex == 2 ){//lipNotch
			double dOffsetLipNotch = U(10);
			
			Map mapCncExportHoleInTrack1;
			mapCncExportHoleInTrack1.setPoint3d("POSITION",ptDrill - bm.vecX() * dOffsetLipNotch);
			mapCncExportHoleInTrack1.setString("TOOLCODE", sMachineCode[nHCode[i]]);
			CncExport cncExportHoleInTrack1("STEELTOOL", mapCncExportHoleInTrack1);
			bm.addTool(cncExportHoleInTrack1);

			Map mapCncExportHoleInTrack2;
			mapCncExportHoleInTrack2.setPoint3d("POSITION",ptDrill + bm.vecX() * dOffsetLipNotch);
			mapCncExportHoleInTrack2.setString("TOOLCODE", sMachineCode[nHCode[i]]);
			CncExport cncExportHoleInTrack2("STEELTOOL", mapCncExportHoleInTrack2);
			bm.addTool(cncExportHoleInTrack2);
		}
		else{
			Map mapCncExportHoleInTrack;
			mapCncExportHoleInTrack.setPoint3d("POSITION",ptDrill);
			mapCncExportHoleInTrack.setString("TOOLCODE", sMachineCode[nHCode[i]]);
			CncExport cncExportHoleInTrack("STEELTOOL", mapCncExportHoleInTrack);
			bm.addTool(cncExportHoleInTrack);
		}
	
		if (nFlag)
		{
			Vector3d vDraw =vDrillDir2.crossProduct(vy);
			LineSeg ln1 (ptDrill2+vDrillDir2*U(10), ptDrill2-vDrillDir2*U(10));
			LineSeg ln2 (ptDrill2+vDrillDir2*U(10)+vDraw*U(2), ptDrill2+vDrillDir2*U(10)-vDraw*U(2));
			LineSeg ln3 (ptDrill2-vDrillDir2*U(10)+vDraw*U(2), ptDrill2-vDrillDir2*U(10)-vDraw*U(2));
			dp.draw(ln1);
			dp.draw(ln2);
			dp.draw(ln3);
		}
	}
}




#End
#BeginThumbnail





#End
