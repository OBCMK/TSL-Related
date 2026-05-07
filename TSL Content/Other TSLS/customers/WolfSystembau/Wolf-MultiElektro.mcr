#Version 7
#BeginDescription


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");

	String sArType[] = {"E1", "E2s", "E3s", "E4s", "E5s", "E2w", "E3w", "E4w", "E5w"};
	PropString sType0(1, sArType, T("Installation") + " 1");
	PropString sType1(2, sArType, T("Installation") + " 2");
	PropString sType2(3, sArType, T("Installation") + " 3");
	PropString sType3(4, sArType, T("Installation") + " 4");

	String sArForm[] = {T("Round"), T("Square")};
	PropString sForm0(5, sArForm, T("Shape") + " 1");
	PropString sForm1(6, sArForm, T("Shape") + " 2");
	PropString sForm2(7, sArForm, T("Shape") + " 3");
	PropString sForm3(8, sArForm, T("Shape") + " 4");

	PropDouble dHeight0(0, U(300), T("Height") + " 1");
	PropDouble dHeight1(1, U(300), T("Height") + " 2");
	PropDouble dHeight2(2, U(300), T("Height") + " 3");
	PropDouble dHeight3(3, U(300), T("Height") + " 4");

	PropDouble dDepth0(4, U(0), T("Depth") + " 1 " + T("(0 = complete)"));
	PropDouble dDepth1(5, U(0), T("Depth") + " 2 " + T("(0 = complete)"));
	PropDouble dDepth2(6, U(0), T("Depth") + " 3 " + T("(0 = complete)"));
	PropDouble dDepth3(7, U(0), T("Depth") + " 4 " + T("(0 = complete)"));

	PropDouble dDiam0(8, U(70), T("Diameter") + " 1");
	PropDouble dDiam1(9, U(70), T("Diameter") + " 2");
	PropDouble dDiam2(10, U(70), T("Diameter") + " 3");
	PropDouble dDiam3(11, U(70), T("Diameter") + " 4");

	PropDouble dWidth0(12, U(70), T("Width") + " 1 " + ("(only squared)"));
	PropDouble dWidth1(13, U(70), T("Width") + " 2 " + ("(only squared)"));
	PropDouble dWidth2(14, U(70), T("Width") + " 3 " + ("(only squared)"));
	PropDouble dWidth3(15, U(70), T("Width") + " 4 " + ("(only squared)"));

	String sArWire[] = {T("Bottom"), T("Top"), T("Both")};
	PropString sWire0(9, sArWire, T("Wirechase") + " 1");
	PropString sWire1(10, sArWire, T("Wirechase") + " 2");
	PropString sWire2(11, sArWire, T("Wirechase") + " 3");
	PropString sWire3(12, sArWire, T("Wirechase") + " 4");

	int nArNumWire[] = {0,1,2,3,4};
	PropInt nNumWire0(1, nArNumWire, T("Number of Wirechases") + " 1");
	PropInt nNumWire1(2, nArNumWire, T("Number of Wirechases") + " 2");
	PropInt nNumWire2(3, nArNumWire, T("Number of Wirechases") + " 3");
	PropInt nNumWire3(4, nArNumWire, T("Number of Wirechases") + " 4");

	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));

// bOnInsert
	if(_bOnInsert){
		_Element.append(getElement());
		_Pt0 = getPoint(T("select insertion point"));
		return;
	}	


// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);


// declare standards
	Element el = _Element[0];
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d pt0;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	pt0 = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

vz.vis(_Pt0,3);
// check side
	int nSide = 1;
	if (vz.dotProduct(_Pt0 - pt0) < 0)
		nSide = -1;	

// relocate _Pt0
	_Pt0.setZ(pt0.Z());
	Line lnX;
	lnX = Line(pt0 + vz * el.zone(nSide).dH(), vx);
	if (nSide == -1)
		lnX = Line(pt0 - vz * (el.zone(nSide).dH() + el.zone(0).dH()), vx);	

	_Pt0 = lnX.closestPointTo(_Pt0);

// noch zu definieren !!!
    // lage von _Pt0 darf nicht Elementlänge verlassen

	_Pt0.vis(2);
	pt0.vis(1);

#End
#BeginThumbnail


#End
