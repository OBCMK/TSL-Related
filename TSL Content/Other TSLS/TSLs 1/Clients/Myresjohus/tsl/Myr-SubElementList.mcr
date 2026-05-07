#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
25.02.2009  -  version 1.8










#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 8
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2008 by
*  hsbSOFT N.V.
*  THE NETHERLANDS
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT N.V., or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
* REVISION HISTORY
* -------------------------
*
* Created by: Anno Sportel (as@hsb-cad.com)
* date: 21.04.2008
* version 0.1: 	Pilot version
* Created by: Anno Sportel (as@hsb-cad.com)
* date: 20.10.2008
* version 1.2: 	Rename the tsl from ModuleOrder to SubElementList
*				Add information for delelement-lista to this tsl
* date: 21.10.2008
* version 1.3: Add opening information
* date: 24.10.2008
* version 1.4: Add turning direction for doors to opening name
* date: 26.11.2008
* version 1.5: Subtract wallheight from sillheight. 
* date: 28.11.2008
* version 1.6: Remove color from description
*				Add extra field
*				Remove SP, BSP & M info from description
* date: 10.02.2009
* version 1.7: Header information now on all beams of the sub-element
*				Lifting information added
* date: 25.02.2009
* version 1.8: 	Lifting updated with check for dubble drill on one side (HHV -> HV)
*				Swap V and H for lifting
*				HangSide is retrieved from revit link now
*
*/

//Sublabel2: 
//	MultiwallNumber		0
//	ElementName			1
//	ModuleName			2
//	ModuleName			3
//	Facade					4
//	Color					5
//	Header					6
//	Steelplate				7
//	Color Steelplate			8
//	Lifting					9
//	Door/window			10
//	Description				11
//	Info					12
//	Info 2					13

int nNrOfPositionsInString = 13;

int nIndexMultiElement 		= 0; //On sub-element list
int nIndexElementName 		= 1; //On sub-element list
int nIndexModuleOrder 		= 2; //Used to order the modules on the sub-element list
int nIndexModuleName 		= 3; //On sub-element list
int nIndexFacade 			= 4; //On sub-element list
int nIndexModuleColor 		= 5; //On sub-element list
int nIndexHeader 			= 6; //On sub-element list
int nIndexSteelplate 			= 7; //On sub-element list
int nIndexSteelplateColor 	= 8; //On sub-element list
int nIndexLifting 				= 9; //On sub-element list
int nIndexDoorWindow 		= 10; //On sub-element list
int nIndexModuleDescription	= 11; //On sub-element list
int nIndexModuleInfo		= 12; //On sub-element list
int nIndexModuleInfo2		= 13; //On sub-element list

Unit (1,"mm");
double dEps = U(0.1);

//Catalogue information on the extrusion profiles
String sFileLocation = _kPathHsbCompany+"\\TSL";
String sFileName = "MyresjohusOpeningCatalogue.xml";
String sFullPath = sFileLocation + "\\" + sFileName;
//Read this into a local map
Map mapOpenings;
int bMapIsRead = mapOpenings.readFromXmlFile(sFullPath);
if( !bMapIsRead ){
	reportWarning(TN("|The following file is missing:|")+"\n"+sFullPath);
	eraseInstance();
	return;
} 


//---------------------------------------------------------------------------------------------------------------------
//                                                                     Properties
PropString sModuleColor(0, "Grå", T("|Module Color|"));
PropString sSteelplate(1, "Plåt", T("|Steelplate|"));
PropString sSteelplateColor(2, "Vit", T("|Steelplate Color|"));
PropString sModuleInfo(3, "", T("|Module Information|"));

if( _bOnInsert ){
	if (insertCycleCount()>1) { eraseInstance(); return; }
	PrEntity ssE(T("Select a Set of Elements"), Element());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	
	showDialog("|_Default|");
	return;
}

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

for( int e=0;e<_Element.length();e++ ){
	double dTolerance=U(5);
	
	ElementWallSF el = (ElementWallSF) _Element[e];
	if (!el.bIsValid())
		continue;

	Opening arOp[0];
	arOp.append(el.opening());
	
	Vector3d vx = el.vecX();
	Vector3d vy = el.vecY();
	Vector3d vz = el.vecZ();
	
	//WallHeight
	PlaneProfile ppZn0 = el.profBrutto(0);
	LineSeg lnSegMinMax = ppZn0.extentInDir(vy);
	Point3d ptSegMin = lnSegMinMax .ptStart();
	Point3d ptSegMax = lnSegMinMax .ptEnd();
	double dWallHeight = vy.dotProduct(ptSegMax - ptSegMin);
	String sWallHeight; sWallHeight.formatUnit(dWallHeight, 2, 0);
	
	_Pt0 = el.ptOrg();
	
	Line lnX (_Pt0, vx);
	
	Beam arAllBm[] = el.beam();
	Beam arBmVerticalSorted[] = vx.filterBeamsPerpendicularSort(arAllBm);
	Beam arBm[0];
	arBm.append(arBmVerticalSorted);
	for( int i=0;i<arAllBm.length();i++ ){
		Beam bm = arAllBm[i];
		if( bm.vecX().isPerpendicularTo(vx) ){
			continue;
		}
		arBm.append(bm);
	}
	if( arBm.length() == 0 )return;

	//---------------------------------------------------------------------------------------------------------------------
	//                          Find start and end of modules and fill an array with studs

	Beam arBmModule[0];
	int arNModuleIndex[0];
	int arNLiftingBeam[0];
	String arSModule[0];
	String arSHeader[0];
	String arSLifting[0];
	int arNLifting[0];

	Beam arBmStud[0];
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		
		String sModule = bm.name("module");
		if( bm.type() == _kStud ){
			arBmStud.append(bm);
		}
		if( sModule != "" ){
			arBmModule.append(bm);
			
			int bFirstBeamOfModule = FALSE;
			if( arSModule.find(sModule) == -1 ){
				bFirstBeamOfModule = TRUE;
				
				arSModule.append(sModule);
				arSHeader.append("");
				arSLifting.append("");
			}
			
			if( bm.name("beamCode").token(0) == "HB" ){
				arSHeader[arSModule.find(sModule)] = "B";
			}
			
			String arSSubMapKeys[] = bm.subMapKeys();
			if( arSSubMapKeys.find("Lifting") != -1 ){
				
				Map mapBm = bm.subMap("Lifting");
				int nLiftingBeam = mapBm.getInt("LiftingBeam");
				if( nLiftingBeam ){
					//bm.setColor(3);
					if( bFirstBeamOfModule ){
						if( arSLifting[arSModule.find(sModule)].find("H",0) == -1 )
							arSLifting[arSModule.find(sModule)] += "H";
					}
					else{
						if( arSLifting[arSModule.find(sModule)].find("V",0) == -1 )
							arSLifting[arSModule.find(sModule)] += "V";
					}
				}
			}
			
			arNModuleIndex.append( arSModule.find(sModule) );
		}
	}
	
	double arDMinModule[arSModule.length()];
	double arDMaxModule[arSModule.length()];
	int arBMinMaxSet[arSModule.length()];
	for( int i=0;i<arBMinMaxSet.length();i++ ){
		arBMinMaxSet[i] = FALSE;
	}
	for( int i=0;i<arBmModule.length();i++ ){
		Beam bm = arBmModule[i];
		int nIndex = arNModuleIndex[i];
	
		Point3d arPtBm[] = bm.realBody().allVertices();
		Plane pn(el.ptOrg() , vy);
		arPtBm = pn.projectPoints(arPtBm);
	
		for( int i=0;i<arPtBm.length();i++ ){
			Point3d pt = arPtBm[i];
			double dDist = vx.dotProduct( pt - el.ptOrg() );
			
			if( !arBMinMaxSet[nIndex] ){
				arBMinMaxSet[nIndex] = TRUE;
				arDMinModule[nIndex] = dDist;
				arDMaxModule[nIndex] = dDist;	
			}
			else{
				if( (arDMinModule[nIndex] - dDist) > dEps ){
					arDMinModule[nIndex] = dDist;
				}
				if( (dDist - arDMaxModule[nIndex]) > dEps ){
					arDMaxModule[nIndex] = dDist;
				}
			}
		}
	}

	Point3d arPtMinModule[0];
	Point3d arPtMaxModule[0];
	for( int i=0;i<arSModule.length();i++ ){
		arPtMinModule.append(el.ptOrg() + vx * (arDMinModule[i]) - vx * dTolerance);
		arPtMaxModule.append(el.ptOrg() + vx * (arDMaxModule[i]) + vx * dTolerance);
	}

	for( int i=0;i<arPtMinModule.length(); i++ ){
		arPtMinModule[i].vis(i);
		arPtMaxModule[i].vis(i);
	}
	
	//Order modules
	for(int s1=1;s1<arPtMinModule.length();s1++){
		int s11 = s1;
		for(int s2=s1-1;s2>=0;s2--){
			if( vx.dotProduct(arPtMinModule[s11] - arPtMinModule[s2]) < 0 ){
				arPtMinModule.swap(s2, s11);
				arPtMaxModule.swap(s2, s11);
				arDMinModule.swap(s2, s11);
				arDMaxModule.swap(s2, s11);
				arSModule.swap(s2, s11);
				
				s11=s2;
			}
		}
	}
	
	//Link the opening to the right module
	Opening arOpening[arPtMaxModule.length()];
	Point3d arPtOpening[arPtMaxModule.length()];
	String arSModuleName[arPtMaxModule.length()];
	for (int i=0; i<arOp.length(); i++){
		OpeningSF op = (OpeningSF)arOp[i];
		if( !op.bIsValid() ){
			continue;
		}
		PLine pl=op.plShape();
		Point3d ptCenter = Body(pl, vz).ptCen();
		//ptCenter.setToAverage(pl.vertexPoints(TRUE));
		
		//Compose sOpeningNameSearchKey
		double dOpWidth = op.width();
		String sOpWidth; sOpWidth.formatUnit(dOpWidth, 2, 0);
		double dOpHeight = op.height();
		String sOpHeight; sOpHeight.formatUnit(dOpHeight, 2, 0);
		double dBottomHeight = op.sillHeight() - el.ptOrg().Z();
		String sBottomHeight; sBottomHeight.formatUnit(dBottomHeight, 2, 0);
		String sDetail = op.constrDetail();
		String sOpeningType = op.type().token(0).makeUpper();	
		String sHangsideFromLink =  op.type().token(2);
		
		String sOpeningNameSearchKey = 
			sOpWidth + ";" + 
			sOpHeight + ";" + 
			sBottomHeight + ";" + 
			sDetail + ";" + 
			sOpeningType + ";" + 
			sWallHeight;
		
		for( int j=0;j<arPtMaxModule.length();j++ ){
			Point3d ptMaxModule = arPtMaxModule[j];
			
			if( vx.dotProduct(ptCenter - ptMaxModule) < 0 ){
				arPtOpening[j] = ptCenter;
				ptCenter.vis(j);pl.vis(j);
				arOpening[j] = op;
				String sThisModuleName = "SX"+sOpWidth+"x"+sOpHeight+"-"+sBottomHeight;
				if( mapOpenings.hasMap(sOpeningNameSearchKey) ){
					Map mapThisOpening = mapOpenings.getMap(sOpeningNameSearchKey);
					sThisModuleName = mapThisOpening.getString("OpeningName");
				}
				if( sOpeningType.makeUpper() == "DOOR" ){
					sThisModuleName += sHangsideFromLink;
				}
				
				arSModuleName[j] = sThisModuleName;
				break;
			}
		}
	}

	//Header present?
	String sHeader = "";
	
	//Window door position
	String arSWallTypeDoorWindow[] = {
		"CP",
		"CT"
	};
	String sDoorWindow = "00";
	if( arSWallTypeDoorWindow.find(el.code()) != -1 ){
		sDoorWindow = "15";
	}
	
	//Fill in the subLabel2
	int nIndexLastHeaderFound = 0;
	for (int j=0; j<arBmModule.length(); j++){
		Beam bmModule = arBmModule[j];
				
		int nModuleIndex = arNModuleIndex[j];
		String sModuleName = arSModuleName[nModuleIndex];
		OpeningSF opModuleOpening = (OpeningSF)arOpening[nModuleIndex];
		String sHeader = arSHeader[nModuleIndex];
		String sLifting = arSLifting[nModuleIndex];
		String sOpDescr = opModuleOpening.descrSF();
		String sModuleInfo2;
		//Only part before "-SP" or "-BSP" or "-M"
		int nIndexEndOfStringA = sOpDescr.find("BSP", 0);
		int nIndexEndOfStringB = sOpDescr.find("SP", 0);
		int nIndexEndOfStringC = sOpDescr.find("M", 0);
		int nIndexEndOfString = -1;
		if( nIndexEndOfStringA != -1 ){
			if( nIndexEndOfStringB != -1 && nIndexEndOfStringB < nIndexEndOfStringA ){
				nIndexEndOfString = nIndexEndOfStringB;
			}
			else{
				nIndexEndOfString = nIndexEndOfStringA;
			}
			
			if( nIndexEndOfStringC != -1 && nIndexEndOfStringC < nIndexEndOfString ){
				nIndexEndOfString = nIndexEndOfStringC;
			}
		}
		else if( nIndexEndOfStringB != -1 ){
			if( nIndexEndOfStringC != -1 && nIndexEndOfStringC < nIndexEndOfStringB ){
				nIndexEndOfString = nIndexEndOfStringC;
			}
			else{
				nIndexEndOfString = nIndexEndOfStringB;
			}
		}
		else if( nIndexEndOfStringC != -1 ){
			nIndexEndOfString = nIndexEndOfStringC;
		}
		
		if( nIndexEndOfString != -1 ){
			sOpDescr = sOpDescr.left(nIndexEndOfString - 1 );
			sModuleInfo2 = "X";
		}
		
		if( nModuleIndex != -1 ){
			String sSubLabel = bmModule.subLabel2();
			
			String arSSubLabel[0];
			int nIndexSubLabel = 0; 
			int sIndexSubLabel = 0;
			while(sIndexSubLabel < sSubLabel.length()-1){
				String sTokenSubLabel = sSubLabel.token(nIndexSubLabel);
				nIndexSubLabel++;
				if(sTokenSubLabel.length()==0){
					sIndexSubLabel++;
//					continue;
				}
				else{
					sIndexSubLabel = sSubLabel.find(sTokenSubLabel,0);
				}
				
				arSSubLabel.append(sTokenSubLabel);
			}
			
			while( arSSubLabel.length() <= nNrOfPositionsInString ){
				arSSubLabel.append("");
			}
					//0
			arSSubLabel[nIndexElementName] = el.number();								//1
			arSSubLabel[nIndexModuleOrder] = nModuleIndex;								//2
			arSSubLabel[nIndexModuleName] = sModuleName;								//3
			arSSubLabel[nIndexFacade] = el.code();											//4
			arSSubLabel[nIndexModuleColor] = sModuleColor;								//5
			arSSubLabel[nIndexHeader] = sHeader;											//6
			arSSubLabel[nIndexSteelplate] = sSteelplate;									//7
			arSSubLabel[nIndexSteelplateColor] = sSteelplateColor;							//8
			arSSubLabel[nIndexLifting] = sLifting;											//9
			arSSubLabel[nIndexDoorWindow] = sDoorWindow; 								//10
			arSSubLabel[nIndexModuleDescription] = sOpDescr;							//11
			arSSubLabel[nIndexModuleInfo] = sModuleInfo;									//12
			arSSubLabel[nIndexModuleInfo2] = sModuleInfo2;								//13

			sSubLabel = "";
			for( int k=0;k<arSSubLabel.length();k++ ){
				sSubLabel+=arSSubLabel[k];
				if( k<(arSSubLabel.length()-1) )
					sSubLabel+=";";
				if( k == nNrOfPositionsInString )break;
			}
			
			
			bmModule.setSubLabel2(sSubLabel);
		}
	}
}

eraseInstance();











#End
#BeginThumbnail







#End
