#Version 7
#BeginDescription
version:1.0, Author: Roberto Hallo, rh@hsb-cad.com, date: 2006/Nov/15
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
U(1,"mm");

//Props and basics
String sBmType [] ={T("Non supporting beams"), T("Supporting beams"), T("Jacks over openings")};
PropString sBeamType (0, sBmType , T("Select Beam to be Deleted"));
int nBeamType = sBmType.find(sBeamType);

String sBmDel [] = {T("Left"),T("Rigth"),T("Both")};
PropString sBeamDel (1, sBmDel, T("Beam side to be deleted"));
int nBeamDel = sBmDel.find(sBeamDel);

String sBmQty [] = {T("One"),T("Two"),T("All")};
PropString sBeamQty (2, sBmQty, T("Quantity of beams to be deleted"));
int nBeamQty = sBmQty .find(sBeamQty);

String sBmSill [] = {T("No"), T("Header Length Line"),T("Non supporting beams")};
PropString sBeamSill (3, sBmSill, T("Stretch beam to"));
int nBeamSill = sBmSill.find(sBeamSill);

if( _bOnInsert )
{
	PrEntity ssE(T("Select a set of Openings"),Entity());
 	if (ssE.go())
	{
 		Entity ents[0];
 		ents = ssE.set();
 		for (int i = 0; i < ents.length(); i++ )
		 {
 			Opening op = (Opening)ents[i];
 			_Opening.append(op);
 		 }
	
 	if (ents.length()== 0)eraseInstance();
 	}
	showDialog();
	return;
}//end of _bOnInsert

reportNotice(_Opening.length());

//Parameters that are needed toclone the TSL
TslInst tsl;
String sScriptName;
Vector3d vecUcsX = _XW;
Vector3d vecUcsY = _YW;
Entity lstEnts[0];
Beam lstBeams[0];
Point3d lstPoints[0];
int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];

sScriptName = "Delete beams in Opening";

lstPropInt.setLength(0);
lstPropDouble.setLength(0);
lstPropString.setLength(0);

lstPropString.append(sBeamType);
lstPropString.append(sBeamDel);
lstPropString.append(sBeamQty);
lstPropString.append(sBeamSill);

for (int i=0; i<_Opening.length();i++)
{
	lstEnts.setLength(0);
	lstEnts.append(_Opening[i]);
	tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
	
}

eraseInstance();
return;

#End
#BeginThumbnail

#End
