#Version 7
#BeginDescription
Version 1.0    20.10.2004    th@hsb-systems.de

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
U(1,"mm");

PropString sTyp(0, "", T("Type"));
PropString sDesc(1, "", T("Description"));
PropString sModel(2, "", T("Model"));
PropDouble dLength(0, 0, T("Length"));
PropDouble dDiam(1, 0, T("Diameter"));
PropInt nNum(0, 0, T("Amount"));
PropString sMat(3, "", T("Material"));
PropString sNote(4, "", T("Notes"));



// bOnInsert
	if(_bOnInsert){
		_Element.append(getElement());
		_Pt0 = getPoint();
		showDialog();
		return;
	}	


// declare standards
	Element el = _Element[0];
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d p0;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	p0 = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

// output
	Hardware( sTyp, sDesc, sModel, dLength, dDiam, nNum, sMat, sNote);
	setCompareKey("x" + sTyp + sDesc +  sModel + dLength + dDiam + nNum + sMat + sNote);

//Display
	Display dp(-1);
	dp.addViewDirection(_ZW);
	dp.draw(nNum + "x" + sTyp + " " + dLength  + "/"  + dDiam , _Pt0, _XW, _YW, 1, 0,_kDeviceX);


#End
#BeginThumbnail

#End
