#Version 8
#BeginDescription
Gives user a list of all walls that exceed the length set in the dialog box.
v1.2: 5-MAR-2008: Patrick Duffy (dr@hsb-cad.com): bugfix on panel lengths.  
v1.2: 25-Jul-2007: David Rueda (dr@hsb-cad.com): Bugfix on insertion fixed
v1.1: 25-Jul-2007: David Rueda (dr@hsb-cad.com): Properties and rules added, length now depends on bottom plate 
v1.0: 16-Mar-2007: David Rueda (dr@hsb-cad.com) 
*************************************************************************
 COPYRIGHT
 ---------
 Copyright (C) 2007 by
 hsbSOFT N.V.
 ECUADOR

 The program may be used and/or copied only with the written
 permission from hsbSOFT N.V., or in accordance with
 the terms and conditions stipulated in the agreement/contract
 under which the program has been supplied.
 All rights reserved.
*************************************************************************

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
//Units
U(25,1);

//Properties
String arOptions[]={"TIS"}; 
PropString strOption (0,arOptions, T("Rule to apply"));
//int nRule=arOptions.find(strOption ,0);
//PropDouble dIndianaStraightMax(0,U(192),"Indiana Straight Cut Max");
///PropDouble dIndianaAngledMax(1,U(168),"Indiana Angle Cut Max"); 
PropDouble dPAVAIN_StraightMax(2,U(192.0625),"Straight Cut Max wall length");
PropDouble dPAVAIN_AngledMax(3,U(172),"Angle Cut Max wall length");

if (_bOnInsert)
{		
	//showDialogOnce("_Default");
	PrEntity ssE("\nSelect a set of elements",Element());
	if (ssE.go())
	{
		Entity ents[0]; 
		ents = ssE.set(); 
		// turn the selected set into an array of elements
		for (int i=0; i<ents.length(); i++)
		{
			if (ents[i].bIsKindOf(Wall()))
			{
				_Element.append((Element) ents[i]);
			}
		}
 	}
	if(_Element.length()==0)
		eraseInstance();
	return;
}

//Checking element selected
if(_Element.length()==0){
	eraseInstance();
	return;
}

int nWallsFound=FALSE;

String strMessage = "\n ------------------------------------------------------------------------------------------------------------------------------------------------------------------------\n   Walls exceeding max. length rule:\n ------------------------------------------------------------------------------------------------------------------------------------------------------------------------ ";

for(int i=0 ; i < _Element.length(); i++){	
	Element el=_Element[i];

	if (!el.bIsValid()) 
		continue;

	CoordSys csEl = el.coordSys();
	Vector3d vx=csEl.vecX();
	Vector3d vy=csEl.vecY();
	Vector3d vz=csEl.vecZ();
	
	Beam arBmAll[]=el.beam();
	Beam bmBottomPlate;
	for(int i=0;i<arBmAll.length();i++){
		Beam bm=arBmAll[i];
		if(bm.type()==_kSFBottomPlate){
			bmBottomPlate=bm;
			break;	
		}
	}

	if(bmBottomPlate.bIsValid()){
		//Getting max length of beam
		Body bdBottomBm=bmBottomPlate.realBody();
		Vector3d vBottomX=bmBottomPlate.vecX();
		Point3d ptExtremeOnBottom[]=bdBottomBm.extremeVertices(vBottomX);
		Point3d ptLeft=ptExtremeOnBottom[0];
		Point3d ptRight=ptExtremeOnBottom[ptExtremeOnBottom.length()-1];
		double dBmLength=abs(vBottomX.dotProduct(ptRight-ptLeft));
	
		double dLength;//Length to compare
	
		//Find if beam has angled cuts
		int bHasAngledCuts;
		String sStatus="straight";
	      	//get the angle of the beam on the positive side of the beam
	      	String sCutAngleP = bmBottomPlate.strCutP();
	      	String sCutAngleN = bmBottomPlate.strCutN();
		if(sCutAngleP !="0.00>0.00" || sCutAngleN !="0.00>0.00"){//Beam has angled cut in one or both sides
			bHasAngledCuts=true;
			sStatus="angled";	
		}
		
		if(!bHasAngledCuts){//Bottom beam has straight cuts in bot sides
			/*if(nRule==0){//First string in arOptions ("Indiana")
				dLength=dIndianaStraightMax;
			}
			else if(nRule==1){//Second string in arOptions ("PA-VA")*/
				dLength=dPAVAIN_StraightMax;
			//}
		}
		else{
			/*if(nRule==0){//First string in arOptions ("Indiana")
				dLength=dIndianaAngledMax;
			}
			else if(nRule==1){//Second string in arOptions ("PA-VA")*/
				dLength=dPAVAIN_AngledMax;
			//}
		}
	
		if(dBmLength>dLength){
			 //Display text 	
			strMessage +=T("\n Panel "+el.number()+" exceeds the max length rule: "+sStatus+" cut plates\n");
			nWallsFound=TRUE;
		}	
	}
}

if(!nWallsFound){
        strMessage += "\n    NO WALLS FOUND\n";
}

strMessage += " ------------------------------------------------------------------------------------------------------------------------------------------------------------------------ \n";
reportNotice(strMessage);	
eraseInstance();
return;

#End
#BeginThumbnail




#End
