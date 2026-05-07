#Version 7
#BeginDescription
Version 1.1  06.11.2008   th@hsbCAD.de
Version 1.0  30.03.2006   th@hsbCAD.de
   - beschriftet eine Ortgangtafel
   - Sichtbarkeit auf Planansicht und Dachflächen-Normale begrenzt



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,6,T("Color"));	
	
// on insert
	if (_bOnInsert){
		showDialog();

		ERoofPlane erp = getERoofPlane();
  		_Map.setEntity("erp",erp);
		

		PrEntity ssB(T("Select boards"), Beam());
  		if (ssB.go()) 
   		_Beam = ssB.beamSet();
		
	}// end on insert

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(6);
	
	

	
	
// get erp from map
	ERoofPlane erp;
	Entity ent;
	if (_Map.hasEntity("erp"))
	{
		Entity ent= _Map.getEntity("erp");	
		erp = (ERoofPlane)ent;
	}
	
	if (!erp.bIsValid() || _Beam.length() < 1)
	{
		eraseInstance();
		return;	
	}
	
// declare standards
	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = erp.coordSys();
	ptOrg = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();
	Plane pnErp(ptOrg + vz * U(18), vz);


// Display
	Display dp(nColor);
	dp.addViewDirection(_ZW);
	dp.addViewDirection(vz);	
	dp.dimStyle(sDimStyle);	
	//dp.draw(scriptName(),_Pt0, _XW, _YW, 0,0,_kDeviceX);	
	
			
// order beams
	Beam bm[0];
	bm = vy.filterBeamsPerpendicularSort(_Beam);

// make PP
	PlaneProfile pp(cs);
	pp.transformBy(vz * U(18));
	for (int i = 0; i < bm.length(); i++)
	{
		PlaneProfile ppBm;
		ppBm = bm[i].envelopeBody().extractContactFaceInPlane(pnErp, U(5));
		ppBm.shrink(-U(30));
		pp.unionWith(ppBm);
	}
	pp.shrink(U(30));
	
	dp.draw(pp);
	LineSeg ls;
	ls = pp.extentInDir(vy);

// prepare output
	double dLength =abs(vy.dotProduct(ls.ptStart()-ls.ptEnd()));
	double dWidth =abs(vx.dotProduct(ls.ptStart()-ls.ptEnd()));
	
	String sLength;
	sLength.formatUnit(dLength,2,0);
	String sWidth;
	sWidth.formatUnit(dWidth,2,0);
	Vector3d vxTxt;	vxTxt = ls.ptStart()-ls.ptEnd();  	vxTxt.normalize();
	dp.draw(sLength + " x " + sWidth, ls.ptMid() + vz * U(100), vxTxt, vxTxt.crossProduct(vz), 0, 1.2,_kDevice );
	dp.draw(bm.length() + " " + T("Boards"), ls.ptMid()+ vz * U(100), vxTxt, vxTxt.crossProduct(vz), 0, -1.2,_kDevice );
	dp.draw(ls);
	_Pt0 = ls.ptMid();
	

// compare
	setCompareKey(sWidth+sLength+bm.length());
	
//export
	Map mapSub;
	mapSub.setString("Name", scriptName());
	mapSub.setInt("Qty", 1);
	mapSub.setDouble("Width", dWidth);
	mapSub.setDouble("Length", dLength);
	//mapSub.setDouble("Height", 0);				
	mapSub.setString("Mat", "");
	mapSub.setString("Grade", "");
	mapSub.setString("Info", "");
	mapSub.setString("Volume", "");						
	mapSub.setString("Profile", "");	
	mapSub.setString("Label", bm.length() + " " + T("Boards"));					
	mapSub.setString("Sublabel", "");	
	//mapSub.setString("Type", "" );						
	_Map.setMap("TSLBOM", mapSub);	
	
// dxaout
	dxaout("Width", dWidth / U(1,"mm"));
	dxaout("Length", dLength / U(1,"mm"));
	dxaout("Label",  bm.length() + " " + T("Boards"));	
	dxaout("Name",  scriptName());	


#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0```0`!``#__@`N26YT96PH4BD@2E!%1R!,:6)R87)Y
M+"!V97)S:6]N(%LQ+C4Q+C$R+C0T70#_VP!#`%`W/$8\,E!&049:55!?>,B"
M>&YN>/6ON9'(________________________________________________
M____VP!#`55:6GAI>.N"@NO_____________________________________
M____________________________________Q`&B```!!0$!`0$!`0``````
M`````0(#!`4&!P@)"@L0``(!`P,"!`,%!00$```!?0$"`P`$$042(3%!!A-1
M80<B<10R@9&A""-"L<$54M'P)#-B<H()"A87&!D:)28G*"DJ-#4V-S@Y.D-$
M149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@X2%AH>(B8J2DY25EI>8
MF9JBHZ2EIJ>HJ:JRL[2UMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KAXN/DY>;G
MZ.GJ\?+S]/7V]_CY^@$``P$!`0$!`0$!`0````````$"`P0%!@<("0H+$0`"
M`0($!`,$!P4$!``!`G<``0(#$00%(3$&$D%1!V%Q$R(R@0@40I&AL<$)(S-2
M\!5B<M$*%B0TX27Q%Q@9&B8G*"DJ-38W.#DZ0T1%1D=(24I35%565UA96F-D
M969G:&EJ<W1U=G=X>7J"@X2%AH>(B8J2DY25EI>8F9JBHZ2EIJ>HJ:JRL[2U
MMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KBX^3EYN?HZ>KR\_3U]O?X^?K_P``1
M"`%I`9`#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`#)O]4:`&#H*S+%H`*`"@`H`*`"@!#0#%7H::$(W3\:F>PF
M(GWQ4QW))ZW&%`!0`4`%`%>3[YK![DR)8ON5I#8KH/JP"@`H`*`"@`H`*`"@
M`H`*`('[US/<I_"-7K0R(;DT?W?QK6GL7(?6A(4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`#)O]4:`&#H*S+%H`*`"@`H`*`"@`H`%Z4T2A'Z?C4SV
M!B)]\5,=R2>MQA0`4`%`!0!7D^^:P>Y,B6+[E:0V*Z#ZL`H`*`"@`H`*`"@`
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
'`*`"@`#_V0H`
`




#End
