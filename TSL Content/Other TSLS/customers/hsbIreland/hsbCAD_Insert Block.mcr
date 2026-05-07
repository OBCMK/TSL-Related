#Version 8
#BeginDescription


#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
Unit (1, "mm");

String strBlockNames[0];
String strBlockDrawing[0];

String strPath="C:\\Program Files\\hsbSOFT\\hsbCAD UK\\Support\\Metalwork\\Simpson Strong-Tie\\";


strBlockNames.append("A33");				strBlockDrawing.append(strPath+"A33_3DR0.dwg");	
//Append more if you need






PropString strBlock (0, strBlockNames, T("Select the Block to Insert"));
int nLocation=strBlockNames.find(strBlock);

PropInt nColor (0, 1, T("Select a Color"));

if (_bOnInsert)
{
	showDialog();
	_Beam.append(getBeam("Select a Beam"));
	_Pt0=getPoint("Pick a Point");
	return;
}

if (!_Beam0.bIsValid())
{
	reportNotice("No Valid Beam");
	return;
}

_Pt0=_L0.closestPointTo(_Pt0);

Block blk (strBlockDrawing[nLocation]);
blk.visualize(_Pt0, _X0, _Y0, _Z0, nColor);



#End
#BeginThumbnail


#End
