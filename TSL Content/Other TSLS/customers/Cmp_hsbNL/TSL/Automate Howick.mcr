#Version 7
#BeginDescription
v: 1.0  initial release		Date: 03/Sep/2007 	Author: Alberto Jena (aj@hsb-cad.com)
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
Unit (1, "mm");

if (_bOnInsert)
{ 
	PrEntity ssE(T("|Please select Elements|"), Element());
 	if (ssE.go())
	{
 		Entity ents[0];
 		ents = ssE.set();
 		for (int i = 0; i < ents.length(); i++ )
		{
			Element el = (Element) ents[i];
 			_Element.append(el);
		}
	}

	if (_Element.length()== 0)eraseInstance();

	/*
	//Clonning TSL 
	TslInst tsl;
	String sScriptName = scriptName(); // name of the script
	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
	Entity lstEnts[1];
	Beam lstBeams[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
				
	lstPropString.append(sDimStyle);
	lstPropInt.append(nColor);
	lstPropInt.append(nTextH);
	lstPropInt.append(nOffset);
	lstPropInt.append(dRotation);

	for (int i=0; i<_Opening.length(); i++)
	{
		lstEnts.setLength(0);
		lstEnts.append(_Opening[i]);
		tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,	lstPropInt, lstPropDouble,lstPropString);
	}		
	eraseInstance();*/
	return;
  	
}  	

if (_Element.length()==0) return;  	

for (int k=0; k<_Element.length(); k++)
{
	
	Element el = _Element[k];
	
	if (!el.bIsValid()) continue;
	
	CoordSys cs=el.coordSys();
	Vector3d vx=cs.vecX();
	Vector3d vy=cs.vecY();
	Vector3d vz=cs.vecZ();
	Point3d ptOrg=cs.ptOrg();
	_Pt0=ptOrg;
	Beam bmArr[]=el.beam();
	
	if (bmArr.length()==0) continue;
	
	Beam bmVer[]=vx.filterBeamsPerpendicularSort(bmArr);
	if (bmVer.length()<2) continue;
	
	Beam bmHor[]=vy.filterBeamsPerpendicularSort(bmArr);
	if (bmHor.length()<2) continue;
	
	Beam bmTop=bmHor[bmHor.length()-1];
	Beam bmBottom=bmHor[0];
	Beam bmStudTop[0];
	Beam bmStudBottom[0];
	
	Beam bmStudProv[]=bmTop.filterBeamsCapsuleIntersect (bmVer);
	
	for (int i=0; i<bmStudProv.length(); i++)
	{
		if (bmStudProv[i].hasTConnection(bmTop, U(30), FALSE))
		{
			bmStudTop.append(bmStudProv[i]);
		}
	}
	bmStudProv.setLength(0);
	bmStudProv=bmBottom.filterBeamsCapsuleIntersect (bmVer);
	
	for (int i=0; i<bmStudProv.length(); i++)
	{
		if (bmStudProv[i].hasTConnection(bmBottom, U(30), FALSE))
		{
			bmStudBottom.append(bmStudProv[i]);
		}
	}
	
	//Clonning TSL
	TslInst tsl;
	String sScriptName = "Howick Tool";//scriptName(); // name of the script
	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
	Entity lstEnts[1];
	Beam lstBeams[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	
	
	for (int i=0; i<bmStudTop.length(); i++)
	{
		lstBeams.setLength(0);
		lstBeams.append(bmStudTop[i]);
		lstBeams.append(bmTop);
		
		lstPoints.setLength(0);
		lstPoints.append(Line(bmStudTop[i].ptCen(),bmStudTop[i].vecX()).closestPointTo(Line(bmTop.ptCen(),bmTop.vecX())));
		lstPropString.setLength(0);
		lstPropString.append(T("None"));
		lstPropString.append(T("None"));
		lstPropString.append(T("Female"));
		lstPropString.append(T("None"));
		lstPropString.append(T("Both"));
		lstPropString.append(T("Male"));
		tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,	lstPropInt, lstPropDouble,lstPropString);
	}
	
	for (int i=0; i<bmStudBottom.length(); i++)
	{
		lstBeams.setLength(0);
		lstBeams.append(bmStudBottom[i]);
		lstBeams.append(bmBottom);
		
		lstPoints.setLength(0);
		lstPoints.append(Line(bmStudBottom[i].ptCen(),bmStudBottom[i].vecX()).closestPointTo(Line(bmBottom.ptCen(),bmBottom.vecX())));
		lstPropString.setLength(0);
		lstPropString.append(T("None"));
		lstPropString.append(T("None"));
		lstPropString.append(T("Female"));
		lstPropString.append(T("None"));
		lstPropString.append(T("Both"));
		lstPropString.append(T("Male"));
		tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts,lstPoints, lstPropInt, lstPropDouble, lstPropString);
	}
	
	
	for (int i=0; i<bmHor.length(); i++)
	{
		if (bmHor[i]==bmTop || bmHor[i]==bmBottom)
		{
			bmHor.removeAt(i);
			i--;
		}
	}
	
	
	for (int i=0; i<bmHor.length(); i++)
	{
		Beam bmConnected[]=bmHor[i].filterBeamsTConnection(bmVer, U(30), FALSE);
		for (int j=0; j<bmConnected.length(); j++)
		{
			Body bdHor=bmHor[i].envelopeBody(FALSE, TRUE);
			Body bdVer=bmConnected[j].envelopeBody(FALSE, TRUE);
			
			Beam bmFemale=bmConnected[j];
			Beam bmMale=bmHor[i];
			
			lstBeams.setLength(0);
			lstBeams.append(bmMale);
			lstBeams.append(bmFemale);
		
			lstPoints.setLength(0);
			lstPoints.append(Line(bmMale.ptCen(),bmMale.vecX()).closestPointTo(Line(bmFemale.ptCen(),bmFemale.vecX())));
			lstPropString.setLength(0);
			lstPropString.append(T("None"));
			lstPropString.append(T("None"));
			lstPropString.append(T("Female"));
			lstPropString.append(T("None"));
			lstPropString.append(T("Both"));
			lstPropString.append(T("Male"));
			tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts,lstPoints, lstPropInt, lstPropDouble, lstPropString);
			
			//Body bdResult=bdVer;
			//bdResult.intersectWith(bdHor);
			//bdResult.vis();
		}
	}
}

eraseInstance();
#End
#BeginThumbnail

#End
