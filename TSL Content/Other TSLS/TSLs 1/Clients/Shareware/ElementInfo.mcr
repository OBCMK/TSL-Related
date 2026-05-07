#Version 6
#BeginDescription
fügt zusätzliche Informationen einem Element hinzu  // adds extra info to an element
Version 1.0   24.03.2004   th@hsb-systems.de

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#BeginContents
U(1,"mm");
setExecutionLoops(2);
String sAllDesc[] = {"Info 1","Info 2","Info 3","Info 4","Info 5","Info 6"};
String sAllLayers[] = {T("Tools"), T("Info"), T("Element info"), T("General Items"), T("Always visible")};
String sTxtAllignment[] = {T("Screen"), T("Element")};

PropString sLayer(0,sAllLayers,"Layer",2);
PropString sDisplayDir(1,sTxtAllignment,"Display",0);
PropString s0(2,"",sAllDesc[0]);
PropString s1(3,"",sAllDesc[1]);
PropString s2(4,"",sAllDesc[2]);
PropString s3(5,"",sAllDesc[3]);
PropString s4(6,"",sAllDesc[4]);
PropString s5(7,"",sAllDesc[5]);

String sAllStr[] = {s0,s1,s2,s3,s4,s5};

PropInt nColor (0,11,T("Color"));

PropDouble dScaleFactor(10,1,T("Scale"));


if(_bOnInsert) {
	_Element.append(getElement(T("Select Element")));
	showDialog();
	_Pt0 = _Element[0].coordSys().ptOrg() + _Element[0].coordSys().vecZ() * U(200);
}

// use the elToUse element reference further on
Element el = _Element[0];
CoordSys cs = el.coordSys();
Point3d p0 = cs.ptOrg();
Vector3d vx,vy,vz;
vx = cs.vecX();
vy = cs.vecY();
vz = cs.vecZ();

Vector3d vxDp = _XW;
Vector3d vyDp = _YW;
int nDisplayDir = _kDevice;
if ( sTxtAllignment[0] == sDisplayDir) {
	nDisplayDir = _kDeviceX;
}
else{
	vxDp = vx;
	vyDp = -vz;
}


if (sLayer == sAllLayers[0]) 	assignToElementGroup(el,TRUE,0,'T');
else if (sLayer == sAllLayers[1]) 	assignToElementGroup(el,TRUE,0,'I');
else if (sLayer == sAllLayers[2]) 	assignToElementGroup(el,TRUE,0,'J');
else if (sLayer == sAllLayers[3]) 	assignToElementGroup(el,TRUE,0,'Z');
else if (sLayer == sAllLayers[4]) 	assignToElementGroup(el,TRUE,0,'E');

Display dp(nColor);
dp.addViewDirection(vy);
dp.dimStyle("HSB");
dp.textHeight(U(50)* dScaleFactor);
double dMaxTableWidth;
double dMaxTableHeight;
String sTxt;

sTxt = el.number();
dMaxTableWidth = dp.textLengthForStyle(sTxt,"HSB");
dMaxTableHeight = dp.textHeightForStyle(sTxt,"HSB") * 1.05;

Point3d pX = _Pt0;
dp.draw(sTxt, pX, vxDp , vyDp , 1,-1,nDisplayDir);
double dColWidth;
double dSumColWidth;
String sArTxt[0];

sArTxt = sAllDesc;
pX = _Pt0 + vxDp * U(50)* dScaleFactor - vyDp * dMaxTableHeight * dScaleFactor;

for (int j = 0 ; j < 2; j++) {
	for (int i = 0; i<sAllStr.length(); i++) {
		if (sAllStr[i] != "") {			
			if (dColWidth < dp.textLengthForStyle(sArTxt[i],"HSB"))
				dColWidth = dp.textLengthForStyle(sArTxt[i],"HSB");					
			dp.draw(sArTxt [i], pX, vx, vz, 1,-1,nDisplayDir );
			pX = pX - vyDp  * dp.textHeightForStyle(sTxt,"HSB")* dScaleFactor;
		if (j == 0) dMaxTableHeight = dMaxTableHeight + dp.textHeightForStyle(sAllStr[i],"HSB");
		}	
	}
	sArTxt = sAllStr;
	pX = _Pt0 + vxDp  * (U(50) + dColWidth)* dScaleFactor - vyDp  * dp.textHeightForStyle(sTxt,"HSB") * 1.05 * dScaleFactor;
	dSumColWidth = dSumColWidth + dColWidth;
}
if (dMaxTableWidth < dSumColWidth) dMaxTableWidth =  dSumColWidth;

PLine plFrame (vy);
Point3d ptFrame = _Pt0 - vxDp  * U(20)* dScaleFactor + vyDp  * U(20) * dScaleFactor;
plFrame.addVertex(ptFrame );
plFrame.addVertex(ptFrame + dMaxTableWidth * vxDp  * dScaleFactor);
plFrame.addVertex(ptFrame + dMaxTableWidth * vxDp  * dScaleFactor - vyDp  * dMaxTableHeight* dScaleFactor);
plFrame.addVertex(ptFrame  - vyDp  * dMaxTableHeight* dScaleFactor);
plFrame.addVertex(ptFrame );
dp.draw(plFrame);

#End
#BeginThumbnail

#End
