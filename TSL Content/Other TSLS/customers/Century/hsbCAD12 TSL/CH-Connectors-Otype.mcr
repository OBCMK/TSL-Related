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
	PropString sType(1, "" , T("Type"));
	PropString sTxt2(2, "" , T("Notes"));

	String sArNY[] = {T("No"), T("Yes")};
	PropString sVis3d(3,sArNY,T("Visible 3D"));
	int nVis3d = sArNY.find(sVis3d);
		
		
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));	
	Cut ct(_Pt0,_Z1);
// on insert
	if(_bOnInsert){
		_Beam.append(getBeam(T("Select Beam")));
		//_Beam.append(getBeam(T("Select Female Beam")));	
	
		showDialog()	;
	}
	
	
	
// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);
	
// Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);
	if (!nVis3d)
		dp.addViewDirection(_ZW);
	
// draw text
	String sTxt;
	sTxt.formatUnit(_Beam[0].dW(), sDimStyle);
	dp.draw(sType + " " + sTxt, _Pt0, _XW, _YW, 1,0,_kDeviceX);
	dp.draw(sTxt2, _Pt0, _XW, _YW, 1,-3,_kDeviceX);	
	
// get proup info
	Group gr[0];
	gr = _Beam[0].groups();
	Element el[0];
	for (int e = 0; e < el.length(); e++)
		;//if (el[e].elementLinked().bIsValid()){
			//assign
		//	break;
//}



		dxaout("DESCRIPTION", scriptName());
		dxaout("Type", sType);
		dxaout("Notes", sTxt2);

	exportToDxi(TRUE);
	//disp rep hsbbeam

#End
#BeginThumbnail

#End
