#Version 7
#BeginDescription
AS: 29-05-05: Make tsl work if element is shown from the NON arrow side.
MK:9-2-05: Changed how the opening Description appears.
kr: 20-9-04: Changed the reading orientation.
mk:13-8-04: This is the first sample showing text on the elevation using elemtext.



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

//Script uses mm
Unit (1,"mm");

PropString sDimStyle (0,_DimStyles,"Dimension Style");


//Insert done in script
if( _bOnInsert  ){
	_Viewport.append(getViewport(T("Select a viewport")));
	
	//Pop up dialogbox: user can fill in properties
	showDialog();
	//Return to drawing
	return;
}

//Check if there is a viewport selected.
if( _Viewport.length()==0 ){ eraseInstance(); return; }
//Assign selected viewport to vp.
Viewport vp = _Viewport[0];

//Element in viewport
Element el = vp.element();
//Check if element is valid
if( !el.bIsValid() )return;

//Set coordsys.
CoordSys ms2ps = vp.coordSys();

//1 = NOT mirrored; -1 = mirrored.
int nElIsMirrored = 1;
Vector3d vElZPs = el.vecZ();
vElZPs.transformBy(ms2ps);
if( vElZPs.dotProduct(_ZW) < 0 ) nElIsMirrored = -1;

//Set a display
Display dpElTxt(-1);
dpElTxt.dimStyle(sDimStyle);

//Get all elemtexts from the element.
ElemText arElTxt[] = el.elemTexts();

String sWindow = "WINDOW";
//Loop over all texts and display them.
for(int i=0;i<arElTxt.length();i++){
	ElemText elTxt = arElTxt[i];
	
	Point3d ptElTxt = elTxt.ptOrg();
	ptElTxt.transformBy(ms2ps);
	String sElTxt = elTxt.text();
	String sElTxtCode = elTxt.code();
	String sElTxtSubCode = elTxt.subCode();
	
	if( sElTxtCode == sWindow && sElTxtSubCode == "HEADER" ){
		dpElTxt.draw(sElTxt, ptElTxt, _XW, _YW, nElIsMirrored * 1.2, 5, _kDevice);
	}
	if( sElTxtCode == sWindow && sElTxtSubCode == "TOP" ){
		dpElTxt.draw("Head " + sElTxt, ptElTxt, _XW, _YW, nElIsMirrored * 1.2, -3, _kDevice);
	}
	if( sElTxtCode == sWindow && sElTxtSubCode == "DESCRIPTION" ){
		dpElTxt.draw(sElTxt, ptElTxt, _XW, _YW, nElIsMirrored * 1.2, 0, _kDevice);
	}
	if( sElTxtCode == sWindow && sElTxtSubCode == "BOTTOM" ){
		dpElTxt.draw("Sill " + sElTxt, ptElTxt, _XW, _YW, nElIsMirrored * 1.2, 1, _kDevice );
	}
	if( sElTxtCode == "K-BRACING" ){
		dpElTxt.draw("Vent Ht = " + sElTxt, ptElTxt, _XW, _YW, nElIsMirrored * 0, -6, _kDevice);
	}
}
#End
#BeginThumbnail





#End
