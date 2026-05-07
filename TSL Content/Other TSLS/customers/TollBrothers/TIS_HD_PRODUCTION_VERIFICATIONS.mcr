#Version 8
#BeginDescription
Version 1.6 Checks for UNDERSIZED sheets
Version 1.5 Checks for oversize sheets
Version 1.4 Checks for unsymmetricall opes and inserts Grading TSL. Also ignors med cabs
Version 1.3 FORMATTING ISSUES FIXED BY PD
Version 1.2 Now check for the extra side beams top flag on openings to be true
Version 1.1 Filter horizontal members for blocking pcs
Version 1.0 Use to check items that would cause issues for the shop








#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 6
#KeyWords 
#BeginContents
//Units
U(1,"inch");

int strProp=0,nProp=0,dProp=0;
String arYN[]={"Yes","No"};

PropString strEmpty0(strProp,"- - - - - - - - - - - - - - - -",T("Panel Length Properties"));strProp++;
strEmpty0.setReadOnly(true);
PropString strPLYN(strProp,arYN,T("  Apply This Rule"));strProp++;
PropDouble dPAVAIN_StraightMax(dProp,U(192.0625),"  Max Wall Length (Straight Cut)");dProp++;
PropDouble dPAVAIN_AngledMax(dProp,U(172),"  Max Wall Length (Angle Cut)");dProp++;


PropString strEmpty1(strProp,"- - - - - - - - - - - - - - - -",T("Start/End Stud Check"));strProp++;
strEmpty1.setReadOnly(true);
PropString strSEYN(strProp,arYN,T("  Apply This Rule "));strProp++;
PropDouble dSETol(dProp,U(.0625),"  Tolerance From Bottom PLate End");dProp++;


PropString strEmpty2(strProp,"- - - - - - - - - - - - - - - -",T("Ladder Blocking Check"));strProp++;
strEmpty2.setReadOnly(true);
PropString strBlkYN(strProp,arYN,T("  Apply This Rule  "));strProp++;
PropDouble dBlkTol(dProp,U(.125),"  Tolerance From Blocking Length");dProp++;
PropInt nBlkColor(nProp,1,"  Color For Faulty Beams");nProp++;


PropString strEmpty3(strProp,"- - - - - - - - - - - - - - - -",T("Opening Measurement Check"));strProp++;
strEmpty3.setReadOnly(true);
PropString strOpeYN(strProp,arYN,T("  Apply This Rule   "));strProp++;

PropString strEmpty4(strProp,"- - - - - - - - - - - - - - - -",T("Extra Side Beam for Openings Check"));strProp++;
strEmpty4.setReadOnly(true);
PropString strOpeExtraYN(strProp,arYN,T("  Apply This Rule    "));strProp++;

PropString strEmpty5(strProp,"- - - - - - - - - - - - - - - -",T("Sheathing size check"));strProp++;
strEmpty5.setReadOnly(true);
PropString strOversizeSheet(strProp,arYN,T("  Apply This Rule    "));strProp++;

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

String arNoBottomPlate[0];

String arErrorLadder[0];//Element names

String arErrorStartEnd[0];

String arErrorOpenings[0];//Element names

String arErrorOpeningsEdges[0];//

String arErrorOpeningsExtra[0];//Element names

String arErrorOversizeSheet[0];//Element names


//Checking element selected
if(_Element.length()==0){
	reportMessage("\n    NO WALLS FOUND\n");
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
	
	
	
	
	
	
	
	
	//Check if bottom plate is missing
	
	if(!bmBottomPlate.bIsValid())
	{
		if(arNoBottomPlate.find(el.number())==-1)arNoBottomPlate.append(el.number());	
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
				arErrorWallLength.append(T("Panel "+el.number()+" Exceeds The "+sStatus+ " Max Length Rule\n"));
				nWallsFound=TRUE;
			}	
		}
	}
	
	
	
	
	
	
	
	
	
	
	
	// check for start and end studs
	
	if(strSEYN==arYN[0])
	{
		if(bmBottomPlate.bIsValid()){
			Body bdBP=bmBottomPlate.realBody();
			Point3d arPtBP[]=bdBP.allVertices();
			arPtBP=Line(el.ptOrg(),el.vecX()).orderPoints(arPtBP);
			//get center of beam
			Point3d ptCBm;ptCBm.setToAverage(arPtBP);
			
			//find cossest point left and right
			Point3d arPtElLR[2];
			
			for(int bp=4;bp<arPtBP.length();bp++)
			{
				double dDist=el.vecX().dotProduct(ptCBm-arPtBP[bp]);
				if(dDist<0)
				{
					arPtElLR[0]=arPtBP[bp-1];
					arPtElLR[1]=arPtBP[bp];
					break;
				}
			}
			
			//We go our points chekc the studs
			Beam arBmV[]=el.vecX().filterBeamsPerpendicularSort(arBmAll);
			
			int bErrorStart=1,bErrorEnd=1;
			
			
			Point3d arPtVLR[0];
			arPtVLR.append(arBmV[0].realBody().extremeVertices(el.vecX()));
			arPtVLR.append(arBmV[arBmV.length()-1].realBody().extremeVertices(el.vecX()));
			
			//Check Start
			if(abs(el.vecX().dotProduct(arPtVLR[0]-arPtElLR[0]))<=dSETol)bErrorStart=FALSE;
			
			//Check End
			if(abs(el.vecX().dotProduct(arPtVLR[arPtVLR.length()-1]-arPtElLR[1]))<=dSETol)bErrorEnd=FALSE;
			
			if(bErrorStart && bErrorEnd)arErrorStartEnd.append(T("Panel "+el.number()+" Has Both The START and END Studs At The Wrong Location\n"));
			else if(bErrorStart)arErrorStartEnd.append(T("Panel "+el.number()+" Has The LEFT Stud In The Wrong Location\n"));
			else if(bErrorEnd)arErrorStartEnd.append(T("Panel "+el.number()+" Has The RIGHT Stud In The Wrong Location\n"));
		}
	}
	
	
	
	
	
	
	
	
	
	Beam arBmH[]=el.vecY().filterBeamsPerpendicular(arBmAll);
	
	
	//Check for wrong blocking lengths
	if(strBlkYN==arYN[0])
	{
		for(int bk=0;bk<arBmH.length();bk++)
		{
			Beam bm=arBmH[bk];
			String strMod=bm.module();strMod.makeUpper();
			if(abs(bm.solidLength()-U(14.5))>dBlkTol && (strMod.find("LAD",0)>-1 || strMod.find("LD",0)>-1))
			{
				bm.setColor(nBlkColor);
				
				if(arErrorLadder.find(el.number())==-1)arErrorLadder.append(el.number());	
			}	
		}
	}
	
	
	
	
	
	
	
	
	
	
	//Check Openings
	if(strOpeYN==arYN[0])
	{
		Opening arOp[]=el.opening();
		for(int p=0;p<arOp.length();p++)
		{
			Opening op=arOp[p];
			OpeningSF opSF=(OpeningSF)op;
			Map mp=op.getAutoPropertyMap();
			
			String str1;
			if(opSF.bIsValid())str1=opSF.descrSF();
			str1.makeUpper();
			
			int bIsMedicalCab=FALSE;

			String arStr2[]={"CAB","AP"};
			for(int s=0;s<arStr2.length();s++)
			{
				String str2=arStr2[s];
		
				if(str1.find(str2,0)>-1)
				{
					bIsMedicalCab=TRUE;
					break;	
				}
			}
			if(bIsMedicalCab)continue;
			
			double dOpW=mp.getDouble("Width");
			double dOpIW=mp.getDouble("Rough Width");

			if(abs(dOpW-dOpIW)>U(0.125))
			{
				if(arErrorOpenings.find(el.number())==-1)arErrorOpenings.append(el.number());
			}
			//Check extra side beams on top and bottom
			if(opSF.bIsValid() && strOpeExtraYN==arYN[0])
			{
				int bTop=opSF.bExtraBeamsTop();
				int bBot=opSF.bExtraBeamsBottom();
				
				if(!bTop)
				{
					arErrorOpeningsExtra.append(el.number());
				}	
			}
			//Make sure sides are symetrical
			int nKL=0,nJL=0,nKR=0,nJR=0;
			
			Body bdOpe(op.plShape(),el.vecZ()*U(24),0);
			bdOpe.transformBy(el.vecY()*U(6));
			String strModule="";
			for(int s=0;s<arBmAll.length();s++){
				if(arBmAll[s].realBody().hasIntersection(bdOpe) && arBmAll[s].module().length()>2){
					strModule=arBmAll[s].module();
					break;
				}
			}
			if(strModule.length()<2)continue;
			
			bdOpe.transformBy(-el.vecY()*U(6));
			
			Body bdLeft=bdOpe,bdRight=bdOpe;
			bdLeft.transformBy(-el.vecX()*U(6));
			bdRight.transformBy(el.vecX()*U(6));
			
			for(int s=0;s<arBmAll.length();s++){
				if(arBmAll[s].realBody().hasIntersection(bdLeft) && arBmAll[s].module()==strModule){
					if(arBmAll[s].type()== _kKingStud)nKL++;
					if(arBmAll[s].type()== _kSFSupportingBeam)nJL++;
				}
				else if(arBmAll[s].realBody().hasIntersection(bdRight) && arBmAll[s].module()==strModule){
					if(arBmAll[s].type()== _kKingStud)nKR++;
					if(arBmAll[s].type()== _kSFSupportingBeam)nJR++;
				}
			}
			if(nKL != nKR || nJL != nJR)	arErrorOpeningsEdges.append(el.number() + " has an opening with " + nKL + " left King(s), " + nKR + " right King(s), " + nJL + " left Jack(s) and " + nJR +  " right Jack(s)");
		}
	}
	
	//new SHEATHING CHECK code
	if(strOversizeSheet==arYN[0]){
        Sheet arSh[]=el.sheet(1);
        double dMaxWidth=U(48.01);
        double dMinWidth=U(7.99);

        for(int s=0;s<arSh.length();s++){
            Sheet sh=arSh[s];
            double dSizes[]={sh.dW(),sh.dL()};
          
            if(dSizes[1]<dSizes[0])dSizes.swap(0,1);
          
            if(dSizes[0]<dMinWidth){
                arErrorOversizeSheet.append(el.number() + " has a super tiny sheat that is " + dSizes[0] + " inches wide, \n which is too small for the Swedish Randek Machine");

                break;
            }

            if(dSizes[0]>dMaxWidth){
                arErrorOversizeSheet.append(el.number() + " has an super big huge sheat that is " + dSizes[0] + " inches wide at the fattest part of the sheat");
                break;
            }
	
	/*old SHEATHING CHECK code
	if(strOversizeSheet==arYN[0]){
		Sheet arSh[]=el.sheet(1);
		double dMaxWidth=U(48.01);
		
		for(int s=0;s<arSh.length();s++){
			Sheet sh=arSh[s];
			double dSizes[]={sh.dW(),sh.dL()};
			
			if(dSizes[1]<dSizes[0])dSizes.swap(0,1);
			
			if(dSizes[0]>dMaxWidth){
				arErrorOversizeSheet.append(el.number() + " has an oversize sheet measuring " + dSizes[0] + " inches");
				break;
			}*/
			
				
		}
		
		
		
		
		
		
		
		
		
	}
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	//INSERT GRADING
	TslInst tsl;
	String sScriptName ="TIS_DET_GRADING";

	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
	Beam lstBeams[0];
	Entity lstEnts[1];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
		
	lstEnts[0] =el;
	tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,lstPropInt, lstPropDouble,lstPropString );

}

String strMessage = "";



if(arNoBottomPlate.length()>0)
{
	strMessage+= "\nMISSING BTM PLATES, PLEASE REFRAME WALL AND RERUN PRODUCTION VERIFICATION TSL \n****************************************************************\n";
	for(int i=0;i<arNoBottomPlate.length();i++)
	{
		strMessage+="Panel " + arNoBottomPlate[i]+"\n";
	}	
	strMessage+= "\n";
}
if(arErrorWallLength.length()>0)
{
	
	strMessage+= "\nSOME PANELS EXCEED MAXIMUM LENGTH\n****************************************************************\n";
	for(int i=0;i<arErrorWallLength.length();i++)
	{
		strMessage+=arErrorWallLength[i]+"\n";
	}
}
if(arErrorStartEnd.length()>0)
{
	
	strMessage+= "\nSTART OR END STUDS IN WRONG LOCATION\n****************************************************************\n";
	for(int i=0;i<arErrorStartEnd.length();i++)
	{
		strMessage+=arErrorStartEnd[i]+"\n";
	}
}

if(arErrorLadder.length()>0)
{
	strMessage+= "\nLADDERS FOUND OF INCORRECT WIDTH, SMALL LADDER BLOCKS CHANGED TO RED IN COLOR\n****************************************************************\n";
	for(int i=0;i<arErrorLadder.length();i++)
	{
		strMessage+="Panel " + arErrorLadder[i]+"\n";
	}	

}

if(arErrorOpenings.length()>0)
{
	strMessage+= "\nOPENINGS FOUND TO BE MEASURE TO INSIDE OF FRAME\n****************************************************************\n";
	for(int i=0;i<arErrorOpenings.length();i++)
	{
		strMessage+="Panel " + arErrorOpenings[i]+"\n";
	}	
}

if(arErrorOpeningsExtra.length()>0)
{
	strMessage+= "\nOPENINGS FOUND TO HAVE EXTRA SIDE BEAMS TURNED OFF.\n****************************************************************\n";
	for(int i=0;i<arErrorOpeningsExtra.length();i++)
	{
		strMessage+="Panel " + arErrorOpeningsExtra[i]+"\n";
	}	
}
if(arErrorOpeningsEdges.length()>0)
{
	strMessage+= "\nOPENINGS ARE UNSYMMETRICAL.  SYMMATRY IS IMPORTANT TO SHIPBUILDERS AND CAD, APPARENTLY.\n****************************************************************\n";
	for(int i=0;i<arErrorOpeningsEdges.length();i++)
	{
		strMessage+="Panel " + arErrorOpeningsEdges[i]+"\n";
	}	
}
if(arErrorOversizeSheet.length()>0)
{
	strMessage+= "\nYO.  Pump the brakes on this one, kiddo, and then kindly pull this CAD BUS over to the side of the road.\nYour sheathing has some serious issues.\n****************************************************************\n";
	for(int i=0;i<arErrorOversizeSheet.length();i++)
	{
		strMessage+="Panel " + arErrorOversizeSheet[i]+"\n";
	}	
}
if(arNoBottomPlate.length()+arErrorWallLength.length()+arErrorStartEnd.length()+arErrorLadder.length()+arErrorOpenings.length()+arErrorOversizeSheet.length()==0)
{
	strMessage +="ALL CHECKS ARE FRESH. Please check construction.\nAlso keep in mind that stagnation breeds incompetence\n  ";
}

reportNotice(strMessage);	




eraseInstance();
return;



















#End
#BeginThumbnail













#End
