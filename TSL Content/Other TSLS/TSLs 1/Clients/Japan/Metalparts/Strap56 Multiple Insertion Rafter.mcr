#Version 7
#BeginDescription
v 1.2 Modify by: Roberto Hallo, rh@hsb-cad.com, Date: 2007/Jul/20 (Add Rafters)

v 1.1 Modify by: Roberto Hallo, rh@hsb-cad.com, Date: 2006/Oct/10
v 1.0 Modify by: Roberto Hallo, rh@hsb-cad.com, Date: 2006/Oct/06

IMPORTANT: Multiple Insertion for: "Strap05 for Rafter Top" and "Strap06 for Rafter Side".


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
Unit(1,"mm");

String strModel[]= {T("Strap05 for Rafter Top"), T("Strap06 for Rafter Side")};
PropString strModels (0, strModel, T("Select the Strap"), 0);
int nModel=strModel.find(strModels);

String strModel1[]= {"S - 45", "S - 50", "S - 65", "S - 90", "SW - 67"};
PropString strModels1 (1, strModel1, T("Select the Model"), 0);
int nModel1=strModel1.find(strModels1);

PropDouble dOffsetUpDown (0,U(0),T("Offset Upper or Lower Direction"));

String strYesNo[]= {T("No"), T("Yes")};
PropString strDisplay (2,strYesNo, T("Display Model"), 0);

String strDispHang[]= {T("Hanger"), T("Sign Vertical"), T("Sign Horizontal"),T("Symbol")};
PropString strDisp (3,strDispHang, T("Display Hanger or Sing"), 0);

PropInt prColor (0,9,T("Hanger, Sign or Symbol Color"));

if( _bOnInsert )
{
	showDialogOnce();
	PrEntity ssE(T("Select a set of beams"),Beam());
	if( ssE.go() ) {
	_Beam = ssE.beamSet();
	}
	return;
}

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

if (nModel==0)
{	
	sScriptName = "Strap05 for Rafter Top"; // name of the script (rh, 2006-10-06)
	lstPropString.append(strModels1);
	lstPropString.append(strDisplay);
	lstPropString.append(strDisp);
	lstPropDouble.append(dOffsetUpDown);
	lstPropInt.append(prColor);
}
else
{
	sScriptName = "Strap06 for Rafter Side"; // name of the script (rh, 2006-10-06)
	lstPropString.append(strModels1);
	lstPropString.append(strDisplay);
	lstPropString.append(strDisp);
	lstPropDouble.append(dOffsetUpDown);
	lstPropInt.append(prColor);
}

//AutoMatic insertion---------------------------
//copy the list of selected entities,ssE, to a local array,ents 
//turn the selectet set into an array of beams
//int arNValidVerticalBmType[] = {_kStud,_kKingStud,_kSFSupportingBeam};

int arNValidRafter[] = {_kDakCenterJoist, _kRafter};

Beam ssBeams[0];
Beam ssRafters[0];
for (int i =0; i<_Beam.length(); i++)
{
	Beam bm = (Beam)_Beam[i];
	if(arNValidRafter.find(bm.type())!=-1)
		ssBeams.append(bm);
}//for (int i =0; i<_Beam.length(); i++){

if (ssBeams.length()<1) { eraseInstance(); return;}

_Pt0=ssBeams[0].ptCen();

//report the number of beams
//reportMessage ("\n"+T("number of beams selected:") + ssBeams.length());
Beam listFemaleBeams[0];		//Female beams
Beam bmUsedFemale[0];
for( int i = 0; i< ssBeams.length(); i++)
{
	Vector3d vecMX=ssBeams[i].vecX();
	if (vecMX.dotProduct(_XW)<0)
		vecMX=-vecMX;
	
	Body bd=ssBeams[i].envelopeBody();
	bd.transformBy(vecMX*U(100));
	for (int j=0;j<ssBeams.length(); j++)
	{
		if (bd.hasIntersection(ssBeams[j].envelopeBody()) && ssBeams[j]!=ssBeams[i])
			{
			lstBeams.setLength(0);
			lstBeams.append(ssBeams[i]);
			lstBeams.append(ssBeams[j]);
			tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
			}
	}
}

eraseInstance();




#End
#BeginThumbnail


#End
