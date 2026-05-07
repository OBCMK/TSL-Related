#Version 7
#BeginDescription
Version 1.0   27.07.2005   h@hsbcad.de
   -fügt einen Text ein. Text hängt an Linie, die durch zwei Punkte gewählt wird.
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 2
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	
	PropString sText(1,T("tell me something"), T("Text"));
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));
	
// bOnInsert
	if(_bOnInsert){
		_Pt0 = getPoint();
		_PtG.append(getPoint());
		showDialog();
		return;
	}

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);

// invalid
	if (_PtG.length() < 1){
		eraseInstance();
		return;
	}

// declare standards	
	CoordSys cs;
	Vector3d vx, vy, vz;
	vx = _XW;
	vz = _ZW;
	vy = vz.crossProduct(vx);
	
// direction text
	int nX = 1;
	if((_PtG[0] - _Pt0).dotProduct(vx) < 0){
		nX = -1;
	}
	
// Points and lines
	Point3d pt = _PtG[0] + vx * nX * 50;
	PLine pl1 (_Pt0, _PtG[0]);
	PLine pl2 (_PtG[0], pt);
	_Pt0.vis();
	_PtG[0].vis();
	pt.vis();

// display
	Display dp(nColor);
	dp.draw(pl1);
	dp.draw(pl2);
	dp.draw(sText, pt, vx, vy, nX,1, _kDeviceX);
#End
#BeginThumbnail

#End
