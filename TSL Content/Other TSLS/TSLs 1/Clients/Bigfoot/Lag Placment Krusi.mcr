#Version 8
#BeginDescription
Can be used for lag bolds only. The lateral offset is applied if the extrusion profile of the beam contains "DLog" in its name.
The top log does not have the tongue height added if it is less then 3/4 of the height of the previous one.


#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 0
#MajorVersion 2
#MinorVersion 0
#KeyWords 
#BeginContents
Unit (1, "mm");
PropDouble dDiam(10, U(15), "Diameter drill");
PropDouble dDiamSink(11, U(38), "Diameter sink hole");
PropDouble dDepthSink(12, U(25), "Depth sink");
PropDouble dDepthTongue(13, U(9.6), "Tongue height for extra depth");
PropDouble dOffsetX(14, U(46), "Drilling Offset");
PropDouble dLatOffsetDlog(15, U(6.35), "Lateral Offset for DLog only");

PropInt iQtyFreeCourses (1, 0, "Qty. free courses");

String strDirOffsetTypes[]={"Along first log","Inverted"};
PropString strOffset (0,strDirOffsetTypes,"Offset direction");


Beam bmMale[] = _ZW.filterBeamsPerpendicularSort(_Beam);
if (bmMale.length() == 0) return;

// only for DLog extrusion profiles do the offset in Y dir 
// such that the drill will end up in the middle of the tongues.
Vector3d vecYOffset(0,0,0);
String strExtrProfBeam0 = bmMale[0].extrProfile();
if (strExtrProfBeam0.find("DLog",0)>=0) { 
	vecYOffset = dLatOffsetDlog*bmMale[0].vecY();
}

Vector3d vecXOffset = dOffsetX*bmMale[0].vecX();
if (strOffset == "Inverted")
	vecXOffset = -vecXOffset;

int iXFlag = 1;

for (int i=0; i < bmMale.length(); i++) {
	if (i <= iQtyFreeCourses -1) 
		continue;
	if (i % 2 == 0)
		iXFlag  = 1;
	else
		iXFlag  = -1;
		
	double dLogHeigth = bmMale[i].dD(_ZW); // dimension in _ZW direction
	Vector3d vecHeight = bmMale[i].vecD(_ZW); // vector most aligned with _ZW
	Line axis (bmMale[i].ptCen(), bmMale[i].vecX());
	Point3d pt = axis.closestPointTo(_Pt0); // point on axis of log
	pt += vecXOffset*iXFlag + vecYOffset; // offset in x and y dir
	
	double dSink = dDepthSink+dDepthTongue;
	// find out if it is the top one
	if (i==(bmMale.length()-1) && i>0) { // top one, and i-1 is also valid index
		double dLogHeigthPrevious = bmMale[i-1].dD(_ZW); // dimension in _ZW direction
		if (dLogHeigth<0.75*dLogHeigthPrevious) { // it is a half log at the top
			dSink = dDepthSink; // do not take dDepthTongue into account
		}
	}
	
	Point3d ptTop = pt + 0.5*dLogHeigth*vecHeight; // move point to the top of the log
	Point3d ptDrill = ptTop - dLogHeigth*vecHeight; 
	Point3d ptSink = ptTop - dSink*vecHeight; 
	
	Drill drill (ptTop, ptDrill, dDiam*0.5);
	bmMale[i].addTool (drill);
	Drill drillSink(ptTop, ptSink , dDiamSink*0.5);
	bmMale[i].addTool(drillSink);
}	



#End
#BeginThumbnail


#End
