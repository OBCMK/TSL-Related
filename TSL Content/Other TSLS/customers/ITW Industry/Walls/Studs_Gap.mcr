#Version 8
#BeginDescription
CS-KOS: 17-07-08: - The code is designed to highlight areas between studs which fall between a minimum distance and maximum distance. Primarily to be used for insulation gaps in walls (wall types can be defined in properties or script.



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
Unit (1,"mm");

PropInt minDist(0, 1, T("Enter minimum tolerance between studs"));
PropInt maxDist(1, 50, T("Enter maximum distance between studs"));

PropString sExternalWalls (10, "A;B", T("External Wall Type"));
sExternalWalls.setDescription("Please set the wall types, use ; to insert more than 1");
String arSCodeExternalWalls[0];

for (int i=0; i<10; i++)
{
	String str=sExternalWalls.token(i);
	if (str!="")
	{
		arSCodeExternalWalls.append(str);
	}
}


if (_bOnDbCreated) {
	setPropValuesFromCatalog(_kExecuteKey);
}



if (_bOnInsert) {


// Select Walls
  	PrEntity ssE("\nSelect a set of generated walls",ElementWall());
  	if (ssE.go()) {
		Entity ents[0];
    		ents = ssE.set();
    		for (int i=0; i<ents.length(); i++) {
			 Element el = (Element)ents[i];  
			if (el.bIsValid()) {
			 _Element.append(el); 

			}
		}
	}
	if (_kExecuteKey!=""){showDialog();}
return; 
}
int counter=0;
Element el[0];
Display dp(-1);
dp.color(130);
dp.dimStyle("Kos-Model Dims");
dp.textHeight(100);
Point3d pnt1 = _Pt0;
Point3d pnt2 = _Pt0 + U(20)*_YU;
String str1 = "STUD GAP TSL - Delete after use";
dp.draw(str1,pnt1,_XU,_YU,1,1); // draw a string with default text style with lower left corner at pnt1 


//Check if the wall has any beams inside it and do casting at the same time
for (int i=0; i<_Element.length(); i++) {
	Element elTemp =(Element)_Element[i]; // cast the entity to a element
		Beam bmEl[] = elTemp.beam();
		if (bmEl.length()==0) {
			continue;
		}
		String sWallCode=elTemp.code();
		int iWallFound=arSCodeExternalWalls.find(sWallCode);
		if (iWallFound==-1) { continue;}
	el.append(elTemp);
}

//Loop through each element doing the checking
for (int i=0; i<el.length(); i++) {
		//Check if beam is top plates etc. unwanted beams (mainly horizontal beams)
	Beam bmEl[0];
	Beam bmElement[]=el[i].beam();
	for (int j=0; j<bmElement.length();j++) {
		//String array of beams to ignore
		int iExists=0;
		String sBeamIgn[]={"Top Plate", "Bottom Plate", "Transom", "Packer", "Sill"};
		String sBType=bmElement[j].name("type");
		for (int k=0; k<sBeamIgn.length(); k++) {
			int iExistsTemp=sBType.find(sBeamIgn[k],0);
			if (iExistsTemp>=0) {
				iExists=1;
			}
		}
			
		if (iExists!=1) {bmEl.append(bmElement[j]);}
	}
	
	Vector3d vx=el[i].vecX();
	Vector3d vy=el[i].vecY();
	Vector3d vz=el[i].vecZ();	
		
	//Loop through beams within element
	for (int j=0;j<bmEl.length(); j++) {

		Beam bmCurr=bmEl[j];
		Beam bmNearest[0];
		double dBeamDists[0];
		Point3d bmCurrCen=bmCurr.ptCen(); 

		//Search for nearest beams
		//Retrieve list of all distances from current beam
		for (int x=0; x<bmEl.length(); x++) {
			Vector3d vVecCheck=bmCurrCen-bmEl[x].ptCen();
			double dDistCheck=bmCurrCen*vx-bmEl[x].ptCen()*vx;
			dBeamDists.append(dDistCheck);
		}
		double dPos=0;
		double dNeg=0;
		for (int x=0; x<dBeamDists.length(); x++) {
			if (dBeamDists[x]<=0) {continue;}	//All Positive values
			else {
				if (dPos==0) {dPos=dBeamDists[x];}
				else if (dPos>=dBeamDists[x]) {dPos=dBeamDists[x];}
			}
		}
		for (int x=0; x<dBeamDists.length(); x++) {
			if (dBeamDists[x]>=0) {continue;}	//All Negative values
			else {
				if (dNeg==0) {dNeg=dBeamDists[x];}
				else if (dNeg<=dBeamDists[x]) {dNeg=dBeamDists[x];}
			}
		}
				bmCurrCen.vis(4);
		//Add beams for nearest +ve and -ve beams to array by finding value in dBeamDists array
		int nNegZeroFlag=0;
		int nPosZeroFlag=0;
		Beam bmPos;
		Beam bmNeg;		
		if (dNeg==0) {
			nNegZeroFlag=1;
		}
		if (dNeg!=0) {
			int nIndex = dBeamDists.find(dNeg);
			if (nIndex!=-1 && nNegZeroFlag!=1) {
				bmNeg=bmEl[nIndex];
			}
			
		}
		if (dPos==0) {
			nPosZeroFlag=1;
		}
		if (dPos!=0) {
			int nIndex = dBeamDists.find(dPos);
			if (nIndex!=-1) {
				bmPos=bmEl[nIndex];
			}
		}
		//============//
		//Find points of intersection for bmCurr centre and realbody in vx direction
		Body bmCurrBody=bmCurr.realBody();
		Line lnCurr(bmCurrCen,vx);
		Point3d ptCurrEndPts[]=bmCurrBody.intersectPoints(lnCurr);
		Point3d ptCurrNeg=ptCurrEndPts[0];
		Point3d ptCurrPos=ptCurrEndPts[1];
		//Find points of intersection for bmNearest[0] - Negative centre and realbody in vx direction
		Point3d ptNegNeg;
		Point3d ptNegPos;
		Point3d ptPosNeg;
		Point3d ptPosPos;

//		if (bmNearest.length()==2) {
			if (bmPos.bIsValid()) {
				Body bmNegBody=bmPos.realBody();
				Line lnNeg(bmPos.ptCen(),vx);
				Point3d ptNegEndPts[]=bmNegBody.intersectPoints(lnNeg);
				ptNegNeg=ptNegEndPts[0];
				ptNegPos=ptNegEndPts[1];
			}
			//Find points of intersection for bmNearest[1] - Positive centre and realbody in vx direction
			if (bmNeg.bIsValid()) {
				Body bmPosBody=bmNeg.realBody();
				Line lnPos(bmNeg.ptCen(),vx);
				Point3d ptPosEndPts[]=bmPosBody.intersectPoints(lnPos);
				ptPosNeg=ptPosEndPts[0];
				ptPosPos=ptPosEndPts[1];
			}

		//Get distance between current beam edge and negative beam edge in vx direction
		double dDistPos=0;
		double dDistNeg=0;
		if (ptNegPos.X()!=0 && ptNegPos.Y()!=0 && ptNegPos.Z()!=0){
			dDistNeg=ptNegPos*vx-ptCurrNeg*vx;
		}
		//Get distance between current beam edge and positive beam edge in vx direction

		if (ptPosNeg.X()!=0 && ptPosNeg.Y()!=0 && ptPosNeg.Z()!=0){
			dDistPos=ptPosNeg*vx-ptCurrPos*vx;	
		}
		//Draw Less than X error in Model
		//Positive
		if (dDistPos>=minDist && dDistPos<=maxDist) { //1mm tolerance
			Point3d ptErrCen=ptPosNeg+dDistPos/2*-vx;
			PLine pLine(vy);
			pLine.createCircle(ptErrCen, vy, 200);
			dp.draw(pLine);
			counter+=1;
		}
		//Negative
		if (dDistNeg>=-minDist && dDistNeg<=-maxDist) { //1mm tolerance
			Point3d ptErrCen=ptNegPos+dDistPos/2*vx;
			PLine pLine(vy);
			pLine.createCircle(ptErrCen, vy, 200);
			dp.draw(pLine);
			counter+=1;
		}
	}
}
reportMessage ("The number of spaces between " + minDist + "mm and " + maxDist + "mm is " + counter);
/* Commented for testing purposes
if (counter==0) {
	reportMessage ("No Errors Found");
	eraseInstance();
	return;
}
*/




#End
#BeginThumbnail




#End
