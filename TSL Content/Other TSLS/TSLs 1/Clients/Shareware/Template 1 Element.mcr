#Version 7
#BeginDescription


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	String sArNY[] = { T("No"), T("Yes")};
	
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));	
	
// on insert
	if (_bOnInsert){
		showDialog();
		_Element.append(getElement());	
		_Pt0 = _Element[0].ptOrg();
		return;
	}
	
// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(5);
	
// declare standards
	if (_Element.length() < 1)
	{
		eraseInstance();
		return;
	}
	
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
	
	vx.vis(ptOrg, 1);
	vy.vis(ptOrg, 3);
	vz.vis(ptOrg, 150);
	
	assignToElementGroup(el, TRUE,0, 'E');
			
// Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);	
	dp.draw(scriptName(), ptOrg, vx, vy, 0,0, _kDeviceX);	
#End
#BeginThumbnail


#End
