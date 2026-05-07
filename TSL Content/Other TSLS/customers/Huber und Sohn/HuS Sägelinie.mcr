#Version 7
#BeginDescription
Version 1.0   09.02.2006   hs@hsbcad.de
   -Sägelinie in best. Zone eines Elements einfügen
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");

	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));
	
	int nArZoneIndex[] = {-5,-4,-3,-2,-1,1,2,3,4,5};
	PropInt nZoneIndex(1,nArZoneIndex,T("Zone index"));
	PropDouble dDepth(0,U(10),T("Depth"));
	PropInt nToolingIndex(2,0,T("Tooling index"));

	String arSSide[]= {T("Left"),T("Right")};
	int arNSide[]={_kLeft, _kRight};
	PropString strSide(1,arSSide,T("Side"));
	int nSide = arNSide[arSSide.find(strSide,0)];

	String sArTurn[]= {T("Against course"),T("With course")};
	int nArTurn[]={_kTurnAgainstCourse, _kTurnWithCourse};
	PropString sTurn(2,sArTurn,T("Turning direction"));
	int nTurn = nArTurn[sArTurn.find(sTurn,0)];

	String sArShoot[]= {T("No"),T("Yes")};
	int nArShoot[]={_kNo, _kYes};
	PropString sShoot(3,sArShoot,T("Overshoot"));
	int nShoot = nArShoot[sArShoot.find(sShoot,0)];

	double dRadius = U(1000,"mm");
	
	PropDouble dAngle(1,30,T("Angle"));

// bOnInsert
	if(_bOnInsert){
		_Element.append(getElement());
		_Pt0 = getPoint(T("select insertion point"));
		_PtG.append(getPoint());
		showDialog();
		return;
	}

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);


// declare standards
	Element el = _Element[0];
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	ptOrg = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();
	
// ElemSaw on Element
	Vector3d vNormal;
	vNormal = _PtG[0] - _Pt0;
	
	ElemSaw ElSaw(nZoneIndex, _Pt0, _PtG[0], vNormal,dDepth,nToolingIndex,nSide,nTurn,nShoot);
	ElSaw.setAngle(dAngle);
	el.addTool(ElSaw);
#End
#BeginThumbnail

#End
