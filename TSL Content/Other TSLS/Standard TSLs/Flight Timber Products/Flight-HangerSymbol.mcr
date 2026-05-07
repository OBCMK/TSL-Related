#Version 8
#BeginDescription



























#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents

	U(1,"mm");	
		
	Vector3d vx = _Map.getVector3d("vecX");
	Vector3d vz =_Map.getVector3d("vecY");
	Vector3d vy =_Map.getVector3d("vecZ");

	double BW = _Beam0.solidWidth();
	double BH =  _Beam0.solidHeight();

	setDependencyOnEntity(_Beam0);

	Vector3d vxl = -vx;

	PropString Namey (0, _Map.getString("Namey"), T("Select Hanger")); 
	PropString Namex (1, _Map.getString("Namex"),"Name/Size");
	PropString NColour (7, _Map.getString("NColour"), T("Colour"));
	PropString sGrpNm1 (3,  _Map.getString("sGrpNm1"), T("House Level group name"));
	PropString sGrpNm2(4,  _Map.getString("sGrpNm2"), T("Floor Level group name"));
	PropString sGrpNmx (5, _Map.getString("sGrpNmx"),T("	Floor Level group name (if Other)"));
	PropInt nQty (6, _Map.getInt("nQty"), T("Quantity"));

	String Colour[] = {	T("Red"),T("Orange"),T("Green"),T("Blue"),T("Yellow"),T("Magenta")		};
	int ColourN[] = { 1,40,3,5,50,6 };
	int ColourZ = ColourN[ Colour.find(NColour,0) ] ;

	if ( sGrpNm2!= "Other" )
	{
		sGrpNmx.set( sGrpNm2 );
	}
		
	Group grpHanger( sGrpNm1 + "\\" + sGrpNmx );
	grpHanger.addEntity(_ThisInst,TRUE,0,'E');
	grpHanger.setBIsDeliverableContainer(TRUE);

	Point3d ptOrigin =  _Map.getPoint3d("ptOrg" ) ;
	ptOrigin = ptOrigin - vy * BH / 2.0;
	
	PLine plMP(vy);
	plMP.addVertex( ptOrigin -vz*(BW*0.5+54)-vxl*U(4));
	plMP.addVertex( ptOrigin -vz*(BW*0.5+54)-vxl*U(9));
	plMP.addVertex( ptOrigin -vz*(BW*0.5+9)-vxl*U(9));
	plMP.addVertex( ptOrigin -vz*(BW*0.5+9)-vxl*U(54));
	plMP.addVertex( ptOrigin -vz*(BW*0.5+4)-vxl*U(54));
	plMP.addVertex( ptOrigin -vz*(BW*0.5+4)-vxl*U(4));
	plMP.close();
	Body bdMP(plMP, vy*50, 1);
	
	PLine plMPr(vy);
	plMPr.addVertex( ptOrigin +vz*(BW*0.5+4)-vxl*U(4));
	plMPr.addVertex( ptOrigin +vz*(BW*0.5+54)-vxl*U(4));
	plMPr.addVertex( ptOrigin +vz*(BW*0.5+54)-vxl*U(9));
	plMPr.addVertex( ptOrigin +vz*(BW*0.5+9)-vxl*U(9));
	plMPr.addVertex( ptOrigin +vz*(BW*0.5+9)-vxl*U(54));
	plMPr.addVertex( ptOrigin +vz*(BW*0.5+4)-vxl*U(54));
	plMPr.close();
	Body bdMPr(plMPr, vy*50, 1);
	
	PLine plMPb(vy);
	plMPb.addVertex( ptOrigin +vz*(BW*0.5+4)-vxl*U(4));
	plMPb.addVertex( ptOrigin +vz*(BW*0.5+4)-vxl*U(54));
	plMPb.addVertex( ptOrigin -vz*(BW*0.5+4)-vxl*U(54));
	plMPb.addVertex( ptOrigin -vz*(BW*0.5+4)-vxl*U(4));
	plMPb.close();
	Body bdMPb(plMPb, vy*50, 1);

	Display dp( ColourZ );

	dp.draw(bdMP);
	dp.draw(bdMPr);
	dp.draw(bdMPb);


	String Namef = (Namey + "-" + Namex);
	
	if(Namey == "Other")
	Namef = (Namex);

	String sCompareKey = (String)Namef;
	setCompareKey(sCompareKey);
	
	//assignToElementGroup(el,TRUE,0,'E');

	exportToDxi(TRUE);
	dxaout("U_Model",Namef);
	dxaout("U_QUANTITY",nQty);
	
	Map mp;
	mp.setString("Name", Namef);
	mp.setInt("Qty", nQty);
	mp.setString("Mat", NColour);
	mp.setString("Info", ColourZ);
	
	_Map.setMap("TSLBOM", mp);
	

























#End
#BeginThumbnail














#End
