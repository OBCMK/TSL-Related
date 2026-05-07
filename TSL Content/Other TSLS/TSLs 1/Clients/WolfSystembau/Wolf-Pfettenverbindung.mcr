#Version 7
#BeginDescription
Version 1.0    20.04.2005   th@hsbCAD.de
   Initialversion, erzeugt Verschraubung zwichen zwei parallelen Pfetten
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



// on insert
	if(_bOnInsert){
   		_Beam.append(getBeam(T("Select beam") +  " 1"));
   		_Beam.append(getBeam(T("Select beam") +  " 2"));
	}

// _Pt0
	_Pt0 = _Beam[0].ptCen();

// find intersection
	Beam bm0, bm1;
	bm0 = _Beam[0];
	bm1 = _Beam[1];
	Body bd0 (bm0.ptCen(), bm0.vecX(), bm0.vecY(), bm0.vecZ(), bm0.dL(), bm0.dW() + U(10), bm0.dH() + U(10), 0,0,0);
	Body bd1 (bm1.ptCen(), bm1.vecX(), bm1.vecY(), bm1.vecZ(), bm1.dL(), bm1.dW() + U(10), bm1.dH() + U(10), 0,0,0);
	Body bdInter;
	bdInter = bd0;
	int nInter = bdInter.intersectWith(bd1);
	bdInter.vis(3);
	
// center point of intersecting body
	Point3d ptInt;
	ptInt = bdInter.ptCen();
	ptInt.vis(2);

// Vectors
	Vector3d vx,vy,vz;
	vx = ptInt - bm0.ptCen();
	vx.normalize();
	vx.vis(bm0.ptCen(),1);
	vx = bm0.vecD(vx);
	vx.vis(ptInt,40);	

// check dir of vx0
	bm0.vecX().vis(bm0.ptCen(),2);
	vy = bm0.vecX();
	if (bm0.vecX().dotProduct(ptInt - bm0.ptCen()) > 0)
		vy = -vy;
	vy.vis(ptInt,3);
	vz = vx.crossProduct(vy);
	vz.vis(ptInt,150);

// stahlteilausgabe
	Hardware( "Schraube", "Flachrundschraube DIN 603", "M16", U("160"), U("12"), 1, "verzinkt", "");
	Hardware( "Nägel", "Flachrundschraube DIN 603", "M16", U("160"), U("12"), 60, "verzinkt", "");

// Metallteil
	//MetalPart mp0(ptInt, vx, vy, vz, U(100), U(100), U(10), 0,0,0);


	//setCompareKey(scriptName() + nStueck + sType)


Drill dr0(ptInt - vx * U(1000), ptInt + vx * U(100), U(20));
bm1.addTool(dr0);
bm0.addTool(dr0);


Display dp(-1);
dp.draw(scriptName(), ptInt, _XW,_YW, 0,0,_kDeviceX);
dp.draw(scriptName(), ptInt, _XW,_YW, 0,-3,_kDeviceX);
#End
#BeginThumbnail

#End
