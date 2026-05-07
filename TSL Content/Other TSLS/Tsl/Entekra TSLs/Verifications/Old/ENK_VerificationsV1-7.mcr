#Version 8
#BeginDescription
Check for 
- Max length of walls.
- Min Sheathing Width.
- Max Sheathign Width.

Modified by: Mick Kelly [mick.kelly@entekra.com]
Date: 24.08.2020 - version 1.7








#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 7
#KeyWords 
#BeginContents
//Units
U(1,"inch");

int strProp=0,nProp=0,dProp=0;
String arYN[]={"Yes","No"};


PropString strPLYN(strProp,arYN,T("  Apply This Rule"));strProp++;
strPLYN.setCategory("Element Length Properties");
PropDouble dPAVAIN_StraightMax(dProp,U(264),"  Max Wall Length (Straight Cut)");dProp++;
dPAVAIN_StraightMax.setCategory("Element Length Properties");
PropDouble dPAVAIN_AngledMax(dProp,U(264),"  Max Wall Length (Angle Cut)");dProp++;
dPAVAIN_AngledMax.setCategory("Element Length Properties");


PropString strOversizeSheetMin(strProp,arYN,T("  Apply This Rule    "));strProp++;
strOversizeSheetMin.setCategory("Min Sheathing Check");
PropDouble dSheathMin(dProp,U(15.99),"  Min Sheathing Width");dProp++;
dSheathMin.setCategory("Min Sheathing Check");



PropString strOversizeSheetMax(strProp,arYN,T("  Apply This Rule    "));strProp++;
strOversizeSheetMax.setCategory("Max Sheathing Check");
PropDouble dSheathMax(dProp,U(47.876),"  Max Sheathing Width");dProp++;
dSheathMax.setCategory("Max Sheathing Check");
dSheathMax.setReadOnly(true);
PropDouble dSheathMaxH(dProp,U(0),"  Max Sheathing Height");dProp++;
dSheathMaxH.setCategory("Max Sheathing Check");
//dSheathMax.setReadOnly(true);

if (_bOnInsert)
{	
	if(insertCycleCount()>1)eraseInstance();
	
	showDialogOnce("_Default");
	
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



String arErrorWallLength[0];

String arErrorOversizeSheetMin[0];//Element names
String arErrorOversizeSheetMax[0];//Element names
String arErrorOversizeSheetMaxH[0];//Element names

String arErrorWidth[0];//Element names
String arErrorHeight[0];//Element names


//Checking element selected
if(_Element.length()==0){
	reportMessage("\n    Please check your selection as no elements have been found\n");
	eraseInstance();
	return;
}
_Pt0=_Element0.ptOrg();

int nWallsFound=FALSE;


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
	
	
	
	
	//Check panel Lengths
	if(strPLYN==arYN[0])
	{
	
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
			String sStatus="Straight";
		      	//get the angle of the beam on the positive side of the beam
		      	String sCutAngleP = bmBottomPlate.strCutP();
		      	String sCutAngleN = bmBottomPlate.strCutN();
			if(sCutAngleP !="0.00>0.00" || sCutAngleN !="0.00>0.00"){//Beam has angled cut in one or both sides
				bHasAngledCuts=true;
				sStatus="Angled";	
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
				arErrorWallLength.append(T("Element Nr:  "+el.number()+" exceeds the "+sStatus+ " Max Length Rule."));
				nWallsFound=TRUE;
			}	
		}
	}
	
	
	//new SHEATHING CHECK code
	if(strOversizeSheetMin==arYN[0]){
        Sheet arSh[]=el.sheet(1);
        double dMinWidth=dSheathMin;

        for(int s=0;s<arSh.length();s++){
            Sheet sh=arSh[s];
            double dSizes[]={sh.dW(),sh.dL()};
          
            if(dSizes[1]<dSizes[0])dSizes.swap(0,1);
          
            if(dSizes[0]<dMinWidth){
                arErrorOversizeSheetMin.append(el.number());

                break;
            }
 					
		}
		
	}
	
			if (strOversizeSheetMax == arYN[0]) {
				Sheet arSh[] = el.sheet(1);
				double dMaxWidth = dSheathMax;
				double dMaxHeight = dSheathMaxH;
				
				
				for (int s = 0; s < arSh.length(); s++) {
					Sheet sh = arSh[s];
					double dSizes[] ={ sh.dW(), sh.dL()};
					
					if (dSizes[1] < dSizes[0])dSizes.swap(0, 1);
					
					if (dSizes[0] > dMaxWidth) {
						arErrorOversizeSheetMax.append(el.number());
						arErrorWidth.append(sh.dW());
						break;
					}
					if (dSizes[1] > dMaxHeight) {
						arErrorOversizeSheetMaxH.append(el.number());
						arErrorHeight.append(sh.dL());
						break;
					}
							
				}
			}
	
}

String strMessage = "";



if(arErrorWallLength.length()>0)
{
	
	strMessage+= "\nElements exceeding the MAX Element Length rule.\n****************************************************************\n";
	for(int i=0;i<arErrorWallLength.length();i++)
	{
		strMessage+=arErrorWallLength[i]+"\n";
	}
}
if(arErrorOversizeSheetMin.length()>0)
{
	strMessage+= "\nSheathing Min Width (" + dSheathMin + "in) Rule has failed on the following elements. Please review and adjust...\n***********************************************************************************************************************************************\n";
	for(int i=0;i<arErrorOversizeSheetMin.length();i++)
	{
		strMessage+="Element Nr: " + arErrorOversizeSheetMin[i] +"\n";
	}	
}

strMessage+= "\nSheathing Max Width ("+ dSheathMax+"in)/Height ("+ dSheathMaxH+"in) Rules have failed on the following elements. Please review and adjust...\n***********************************************************************************************************************************************\n";
if(arErrorOversizeSheetMax.length()>0)
{
	
	for(int i=0;i<arErrorOversizeSheetMax.length();i++)
	{
		strMessage+="Element Nr: " + arErrorOversizeSheetMax[i]+ "\n";
	}	
	
}
if(arErrorOversizeSheetMaxH.length()>0)
{
	//strMessage+= "\nElements more than the Max Sheathing Height rule.\n****************************************************************\n";
	for(int i=0;i<arErrorOversizeSheetMaxH.length();i++)
	{
		strMessage+="Element Nr: " + arErrorOversizeSheetMaxH[i]+ "\n";
	}	
	
}

reportNotice(strMessage);	

eraseInstance();
return;



















#End
#BeginThumbnail
























#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HOSTSETTINGS">
      <dbl nm="PREVIEWTEXTHEIGHT" ut="L" vl="0.03937008" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BREAKPOINTS" />
    </lst>
  </lst>
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End