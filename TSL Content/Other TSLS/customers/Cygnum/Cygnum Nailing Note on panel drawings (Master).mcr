#Version 7
#BeginDescription
Modify: rh, Date: 2006/Jun/27 Version: 1.2
Modify: rh, Date: 2006/Jun/26 Version: 1.1
Author: Roberto Hallo, Date: 2006/Jun/15, Version: 1.0, rh@hsb-cad.com


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
//Props
PropInt nTextHeight (0, 125, T("Text Height"));
PropInt nColor (1,171,T("Color"));
PropString sDimStyle(1, _DimStyles, T("Text Style"));
PropDouble dOffset (0, U(120), T("Offset of the Note"));
PropString sMessage (2, "Fix 150 DPC", T("Message to Show"));

// bOnInsert
	if(_bOnInsert){
			
	PrEntity ssE(T("Select elements"),Element());
		if( ssE.go() )
		{
		Element elem[0];
		elem = ssE.elementSet();
		for( int i = 0; i < elem.length(); i++ )
		{
			Element el = (ElementWall)elem[i]; // cast the entity to a element    
			_Element.append(el);
		}
	}
		return;
	}//End On Insert	
	

if (_Element.length()==0) return;
Element el = _Element[0];

double dSpacingEdge=-1,dSpacingStud=-1;

//Preparing for cloning tsl
TslInst tsl;
String sScriptName = "Display Message"; // name of the script for sawLines
Vector3d vecUcsX = _XW;
Vector3d vecUcsY = _YW;
Beam lstBeams[0];		
Entity lstEnts[1];
Point3d lstPoints[0];
int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];

//Parameters for clone tsl		

lstPropInt.setLength(0);
lstPropString.setLength(0);
lstPropDouble.setLength(0);			

lstPropInt.append (nTextHeight);//Zone for cloned tsl
lstPropInt.append (nColor);//Tooling index for cloned tsl	
lstPropString.append (sDimStyle);
lstPropString.append (sMessage);

	for(int i = 0; i<_Element.length();i++)
	{
		dSpacingEdge=-1;
		dSpacingStud =-1;
		
		_Pt0=_Element[i].ptOrg();
	Element el=_Element[i];
	TslInst tslinst[]= el.tslInst();
		for(int j = 0; j<tslinst.length();j++)
			{
				if(tslinst[j].scriptName()=="CYGNUM_NailLine")
				{
					Map mapaux = tslinst[j].map();
					if(mapaux.hasDouble("dSpacingEdge"))
					{
  						 dSpacingEdge = mapaux.getDouble("dSpacingEdge");
  					}
					if(mapaux.hasDouble("dSpacingStud"))
					{
  						 dSpacingStud = mapaux.getDouble("dSpacingStud");
  					}
				}
			}
			
	if (dSpacingEdge == -1 && dSpacingStud == -1 ) 
	
	continue;
		
	Vector3d vx = el.vecX();
	Vector3d vy = el.vecY();
	Vector3d vz = el.vecZ();
	Beam arBeamHor [] = vy.filterBeamsPerpendicularSort(el.beam());
	
	Point3d ptBas=arBeamHor[0].ptCen()-vy*U(1000);
	
	String stText = "OSB to be Nailed @ "+dSpacingEdge +"/"+dSpacingStud +" Centres";
	lstPropString.setLength(0);
	lstEnts.setLength(0);
	lstEnts.append(el);
	lstPoints.setLength(0);
	lstPropString.append (sDimStyle);
	lstPropString.append (stText);
	lstPropString.append("No");

	lstPoints.append(el.ptOrg());
	lstPoints.append(ptBas);
	
		
	tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString); 
	
	}
eraseInstance();





#End
#BeginThumbnail




#End
