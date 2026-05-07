#Version 8
#BeginDescription
Last modified by:
Alberto Jena (aj@hsb-cad.com)
13.04.2010  -  version 1.1






#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2009 by
*  hsbSOFT 
*  IRELAND
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT, or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
* REVISION HISTORY
* -------------------------
*
* Created by: Alberto Jena (aj@hsb-cad.com)
* date: 28.08.2009
* version 1.0: Release Version
*
* date: 13.04.2010
* version 1.1: Add Support for superframe with diferent size of timbers in the same component 
*/

int nLunit = 2; // architectural (only used for beam length, others depend on hsb_settings)
int nPrec = 0; // precision (only used for beam length, others depend on hsb_settings)

Unit(1,"mm"); // script uses mm

PropString sDimStyle(0,_DimStyles, "Dim Style");
//PropString propHeader(1,"Text can be changed in the OPM","Table header");
PropInt nColor(0,3,"Color");

/*
PropString strMaterial (1,"",T("Materials to exclude from the BOM"));
strMaterial.setDescription(T("Please fill the materials that you dont need to be list on the BOM, use ';' if you want to filter more that 1 material"));


String sArrMaterials[0];
String sExtType=strMaterial;
sExtType.trimLeft();
sExtType.trimRight();
sExtType=sExtType+";";
for (int i=0; i<sExtType.length(); i++)
{
	String str=sExtType.token(i);
	str.trimLeft();
	str.trimRight();
	str.makeUpper();
	if (str.length()>0)
		sArrMaterials.append(str);
}
*/

if (_bOnInsert)
{
	_Pt0 = getPoint("Pick the Insertion Point"); // select point
	Viewport vp = getViewport("Select the viewport from which the element is taken"); // select viewport
	_Viewport.append(vp);
	return;
}

double dOffset=U(3);

int nBeamType[0];
int nLevel[0];

nBeamType.append(_kBlocking);							nLevel.append(6);
nBeamType.append(_kSFJackOverOpening);			nLevel.append(3);
nBeamType.append(_kSFJackUnderOpening);			nLevel.append(3);
nBeamType.append(_kCrippleStud);						nLevel.append(3);
nBeamType.append(_kSFTransom);						nLevel.append(4);
nBeamType.append(_kKingStud);							nLevel.append(3);
nBeamType.append(_kSill);								nLevel.append(4);
nBeamType.append(_kSFAngledTPLeft);					nLevel.append(2);
nBeamType.append(_kSFAngledTPRight);				nLevel.append(2);
nBeamType.append(_kSFBlocking);						nLevel.append(6);
nBeamType.append(_kSFSupportingBeam);				nLevel.append(3);
nBeamType.append(_kStud);								nLevel.append(3);
nBeamType.append(_kSFStudLeft);						nLevel.append(3);
nBeamType.append(_kSFStudRight);						nLevel.append(3);
nBeamType.append(_kSFTopPlate);						nLevel.append(2);
nBeamType.append(_kSFBottomPlate);					nLevel.append(1);
nBeamType.append(_kHeader);							nLevel.append(5);
nBeamType.append(_kLocatingPlate);					nLevel.append(0);
nBeamType.append(_kTypeNotSet);						nLevel.append(6);

int nBeamTypeToAvoid[0];
//nBeamTypeToAvoid.append(_kBlocking);

String sProfiles[]={"39x90-Stud", "39x140-Stud"};
//String sDWidth[]={"39", "39"};
//String sDHeight[]={"90", "140"};

String sLevelName[0];
sLevelName.append("Locating Plate"); //0
sLevelName.append("Bottom Plate"); //1
sLevelName.append("Top Plate"); //2
sLevelName.append("Stud"); //3
sLevelName.append("Transom"); //4
sLevelName.append("Lintel"); //5
sLevelName.append("Blocking"); //6
sLevelName.append("Generic");//Generic should be always the last one in this array

// set the diameter of the 3 circles, shown during dragging
setMarbleDiameter(U(4));

Display dp(nColor); // use color of entity for frame
dp.dimStyle(sDimStyle); // dimstyle was adjusted for display in paper space, sets textHeight

// do something for the last appended viewport only
if (_Viewport.length()==0) return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;


CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
Element el = vp.element();

Beam bmAll[]=el.beam();

Map mpBeams;

for (int i=0; i<bmAll.length(); i++)
{
	Beam bm=bmAll[i];
	int nBmType=bm.type();
	
	int nAvoid=nBeamTypeToAvoid.find(nBmType, -1);
	if (nAvoid!=-1)
		continue;
	
	String sProfile=bm.extrProfile();
	int nValidProfile=sProfiles.find(sProfile, -1);
	
	int nLocation=nBeamType.find(nBmType, -1);
	
	int nLevelValue;
	if (nLocation!=-1) nLevelValue=nLevel[nLocation];
	
	if ((nLocation!=-1 && nValidProfile!=-1) || nLevelValue==6)
	{
		
		//It's one of the groups from above
		String sBeamCategory=sLevelName[nLevelValue];
		mpBeams.appendEntity(sBeamCategory, bm);
		
	}
	//else
	//{
		//Generic Beam
		//mpBeams.appendEntity("Generic", bm);
	//}
}

Point3d ptDraw=_Pt0;
String sTitle="Studs Components";
double dTxtH=dp.textHeightForStyle(sTitle, sDimStyle);
dp.draw(sTitle,ptDraw,_XW,_YW,1,-1);
ptDraw=ptDraw-_YW*(dTxtH*1.5);


for (int t=0; t<sLevelName.length(); t++)
{
	String sGroupName=sLevelName[t];
	Beam arBeam[0];

	// build lists of items to display
	int nNum = 0; // number of different items; make sure nNum is always the size of the arrays
	int arCount[0]; // counter of equal

	String arPos[0]; // posnum
	String arW[0]; // width
	String arH[0]; // height
	String arL[0]; // length or height
	double arDLength[0];
	String arCN[0];
	String arCP[0];
	String arGrade[0];
	
	double dTxtLCount=0;
	double dTxtLPos=0;
	double dTxtLW=0;
	double dTxtLL=0;
	double dTxtLCN=0;
	double dTxtLGrade=0;

	for (int m=0; m<mpBeams.length(); m++)
	{
		if (mpBeams.keyAt(m)==sGroupName)
		{
			Entity ent=mpBeams.getEntity(m);
			Beam bmFromMp=(Beam) ent;
			if (bmFromMp.bIsValid())
				arBeam.append(bmFromMp);
			
		}
	}// End Map Beams Loop
	
	//reportNotice("\n"+sGroupName+" "+arBeam.length());
	
	for (int i=0; i<arBeam.length(); i++)
	{
		// loop over list items
		int bNew = TRUE;
		Beam bm = arBeam[i];
		String sProfile=bm.extrProfile();
		int nValidProfile=sProfiles.find(sProfile, -1);

		String strPos = String(bm.posnum());
		if (strPos=="-1") strPos = "";
		
		double dHeightFront;
		double dHeightBack;
		double dLengthFront;
		double dLengthBack;
		double dWidth;
		String sCutN;
		String sCutP;
		int nDoubleStud=FALSE;
		int nDiferentLengthDoubleStud=FALSE;		
		if (nValidProfile==-1) // Not a Profile Beam
		{
			dHeightFront=bm.dH();
			dWidth=bm.dW();
			dLengthFront=bm.solidLength();
		}
		else
		{
			nDoubleStud=TRUE;
			Map mpBeam=bm.subMap("mpBeam");
			if (mpBeam.hasDouble("dHeightFrontBeam"))
			{
				dHeightFront=mpBeam.getDouble("dHeightFrontBeam");
				dHeightBack=mpBeam.getDouble("dHeightBackBeam");
				dWidth=mpBeam.getDouble("dWidth");
				dLengthFront=mpBeam.getDouble("dLength");
				sCutN=mpBeam.getString("x");
				sCutP=mpBeam.getString("y");
				if (mpBeam.hasString("dSizeFloor"))
				{
					nDiferentLengthDoubleStud=TRUE;
					double dSizeFloor;
					dSizeFloor=mpBeam.getDouble("dSizeFloor");
					dLengthBack=dLengthFront-dSizeFloor;
				}
				else
				{
					dLengthBack=dLengthFront;
				}
			}
		}
		
		String sHeightFront;
		String sHeightBack;
		String sWidth;
		String sLengthFront;
		String sLengthBack;
		
		sHeightFront.formatUnit(dHeightFront, sDimStyle);
		sHeightBack.formatUnit(dHeightBack, sDimStyle);
		sWidth.formatUnit(dWidth, sDimStyle);
		sLengthFront.formatUnit(dLengthFront, sDimStyle);
		sLengthBack.formatUnit(dLengthFront, sDimStyle);

		for (int l=0; l<nNum; l++)
		{
			if ( (sHeightFront==arH[l]) && (strPos==arPos[l]) && (sWidth==arW[l]) && (sLengthFront==arL[l]))
			{
				bNew = FALSE;
				arCount[l]++;
				//if (nValidProfile!=-1)//Increase the amount by 2 when the beam ia aprofile
				//	arCount[l]++;

				break; // out of inner for loop, we have found the equal one
			}
		}
		if (bNew)
		{
			arCount.append(1);
			arW.append(sWidth);
			arL.append(sLengthFront);
			arDLength.append(dLengthFront);
			arPos.append(strPos);
			arH.append(sHeightFront);
			arCN.append(bm.strCutN());
			arCP.append(bm.strCutP());
			arGrade.append(bm.grade());

			//Check the space needed for the table
			double dAux=dp.textLengthForStyle("Amount", sDimStyle);
			if (dTxtLCount < dAux)
				dTxtLCount = dAux;
				
			dAux=dp.textLengthForStyle(strPos, sDimStyle);
			if (dTxtLPos < dAux)
				dTxtLPos= dAux;
				
			dAux=dp.textLengthForStyle(sWidth+ " x " +sHeightFront, sDimStyle);
			if (dTxtLW < dAux)
				dTxtLW= dAux;

			dAux=dp.textLengthForStyle(sLengthFront, sDimStyle);
			if (dTxtLL< dAux)
				dTxtLL= dAux;
				
			dAux=dp.textLengthForStyle(bm.strCutN()+" - "+bm.strCutP(), sDimStyle);
			if (dTxtLCN< dAux)
				dTxtLCN= dAux;
				
			dAux=dp.textLengthForStyle(bm.grade(), sDimStyle);
			if (dTxtLGrade < dAux)
				dTxtLGrade= dAux;

			nNum++;
		}
		if (nDoubleStud)
		{
			for (int l=0; l<nNum; l++)
			{
				if ( (sHeightBack==arH[l]) && (strPos==arPos[l]) && (sWidth==arW[l]) && (sLengthBack==arL[l]))
				{
					bNew = FALSE;
					arCount[l]++;
					//if (nValidProfile!=-1)//Increase the amount by 2 when the beam ia aprofile
					//	arCount[l]++;
	
					break; // out of inner for loop, we have found the equal one
				}
			}
			if (bNew)
			{
				arCount.append(1);
				arW.append(sWidth);
				arL.append(sLengthBack);
				arDLength.append(dLengthBack);
				arPos.append(strPos);
				arH.append(sHeightBack);
				arCN.append(bm.strCutN());
				arCP.append(bm.strCutP());
				arGrade.append(bm.grade());
	
				//Check the space needed for the table
				double dAux=dp.textLengthForStyle("Amount", sDimStyle);
				if (dTxtLCount < dAux)
					dTxtLCount = dAux;
					
				dAux=dp.textLengthForStyle(strPos, sDimStyle);
				if (dTxtLPos < dAux)
					dTxtLPos= dAux;
					
				dAux=dp.textLengthForStyle(sWidth+ " x " +sHeightBack, sDimStyle);
				if (dTxtLW < dAux)
					dTxtLW= dAux;
	
				dAux=dp.textLengthForStyle(sLengthBack, sDimStyle);
				if (dTxtLL< dAux)
					dTxtLL= dAux;
					
				dAux=dp.textLengthForStyle(bm.strCutN()+" - "+bm.strCutP(), sDimStyle);
				if (dTxtLCN< dAux)
					dTxtLCN= dAux;
					
				dAux=dp.textLengthForStyle(bm.grade(), sDimStyle);
				if (dTxtLGrade < dAux)
					dTxtLGrade= dAux;
	
				nNum++;
			}

		}
	}	
	
	if (arBeam.length()>0)
	{
		//The information of that Group is ready to display
		//Display the Title of the Group
		dp.draw(sGroupName,ptDraw,_XW,_YW,1,-1);
		ptDraw=ptDraw-_YW*(dTxtH*1.5);
		Point3d ptBaseLine=ptDraw;
		//Check if the title is not bigger than the text on the columns
		
		double dAux=dp.textLengthForStyle("Ref", sDimStyle);
		if (dTxtLPos < dAux)
			dTxtLPos= dAux;
		
		dAux=dp.textLengthForStyle("Dimension", sDimStyle);
		if ( (dTxtLW) < dAux)
			dTxtLW= dAux;

		dAux=dp.textLengthForStyle("Length", sDimStyle);
		if (dTxtLL< dAux)
			dTxtLL= dAux;
		
		dAux=dp.textLengthForStyle("Angle", sDimStyle);
		if (dTxtLCN< dAux)
			dTxtLCN= dAux;

		//Display the Title of each column
		dp.draw("Ref",ptBaseLine,_XW,_YW,1,-1);
		ptBaseLine=ptBaseLine+_XW*(dTxtLPos+U(dOffset));

		dp.draw("Dimension",ptBaseLine,_XW,_YW,1,-1);
		ptBaseLine=ptBaseLine+_XW*(dTxtLW+U(dOffset));

		dp.draw("Length",ptBaseLine,_XW,_YW,1,-1);
		ptBaseLine=ptBaseLine+_XW*(dTxtLL+U(dOffset));
		
		dp.draw("Angle",ptBaseLine+_XW*(dTxtLCN*0.4),_XW,_YW,1,-1);
		ptBaseLine=ptBaseLine+_XW*(dTxtLCN+U(dOffset));

		dp.draw("Amount",ptBaseLine,_XW,_YW,1,-1);
		ptBaseLine=ptBaseLine+_XW*(dTxtLCount+U(dOffset));

		dp.draw("Grade",ptBaseLine,_XW,_YW,1,-1);
		ptBaseLine=ptBaseLine+_XW*(dTxtLGrade+U(dOffset));

		ptDraw=ptDraw-_YW*(dTxtH*1.5);
				
		//Sort the Arrays to Display
		
		int nNrOfRows=arPos.length();
		int bAscending=TRUE;
		
		for(int s1=1; s1<nNrOfRows; s1++)
		{
			int s11 = s1;
			for(int s2=s1-1; s2>=0; s2--)
			{
				int bSort = arDLength[s11] > arDLength[s2];
				if( bAscending )
				{
					bSort = arDLength[s11] < arDLength[s2];
				}
				if( bSort )
				{
					arPos.swap(s2, s11);
					arW.swap(s2, s11);
					arH.swap(s2, s11);
					arL.swap(s2, s11);
					arDLength.swap(s2, s11);
					arCN.swap(s2, s11);
					arCP.swap(s2, s11);
					arCount.swap(s2, s11);
					arGrade.swap(s2, s11);
		
					s11=s2;
				}
			}
		}
		
		
		for(int s1=1; s1<nNrOfRows; s1++)
		{
			int s11 = s1;
			for(int s2=s1-1; s2>=0; s2--)
			{
				int bSort = arH[s11] < arH[s2];
				if( bAscending )
				{
					bSort = arH[s11] > arH[s2];
				}
				if( bSort )
				{
					arPos.swap(s2, s11);
					arW.swap(s2, s11);
					arH.swap(s2, s11);
					arL.swap(s2, s11);
					arDLength.swap(s2, s11);
					arCN.swap(s2, s11);
					arCP.swap(s2, s11);
					arCount.swap(s2, s11);
					arGrade.swap(s2, s11);

					s11=s2;
				}
			}
		}
		//End of the sorting
		
		
		
		for (int d=0; d<arPos.length(); d++)
		{
			ptBaseLine=ptDraw;

			//Display the Values of each row
			dp.draw(arPos[d],ptBaseLine,_XW,_YW,1,-1);//+_XW*(dTxtLPos*.3)
			ptBaseLine=ptBaseLine+_XW*(dTxtLPos+U(dOffset));
	
			dp.draw(arW[d]+" x "+arH[d],ptBaseLine,_XW,_YW,1,-1);
			ptBaseLine=ptBaseLine+_XW*(dTxtLW+U(dOffset));
	
			dp.draw(arL[d],ptBaseLine,_XW,_YW,1,-1);
			ptBaseLine=ptBaseLine+_XW*(dTxtLL+U(dOffset));
	
			dp.draw(arCN[d]+" - "+arCP[d],ptBaseLine,_XW,_YW,1,-1);
			ptBaseLine=ptBaseLine+_XW*(dTxtLCN+U(dOffset));
	
			dp.draw(arCount[d],ptBaseLine+_XW*(dTxtLCount*.45),_XW,_YW,1,-1);
			ptBaseLine=ptBaseLine+_XW*(dTxtLCount+U(dOffset));
	
			dp.draw(arGrade[d],ptBaseLine,_XW,_YW,1,-1);//+_XW*(dTxtLGrade*.45)
			ptBaseLine=ptBaseLine+_XW*(dTxtLGrade+U(dOffset));

			ptDraw=ptDraw-_YW*(dTxtH*1.5);

		}
		ptDraw=ptDraw-_YW*(dTxtH*1.5);
		
	}
}//End loop throw all levels

//BOM for Sheetings
TslInst TSLAll[]=el.tslInst();

TslInst TSLToWork[0];

String strTSLNames[0];
for (int i=0; i<TSLAll.length(); i++)
{
	if (TSLAll[i].map().hasMap("TSLBOM"))
	{
		TSLToWork.append(TSLAll[i]);
		Map mapSub = TSLAll[i].map().getMap("TSLBOM") ;
	
		//sList[0] = tsl0.posnum();
		String sName = mapSub.getString("Name");
		//nQtyParent= mapSub.getInt("Qty") * nPcsList[i];
		//sList[2] =nQtyParent;

	
	
		//Sheet sh=shAll[i];
		//String sName=sh.name();
		//String sMaterial=sh.material();
		//sMaterial.makeUpper();
		int nLocation=strTSLNames.find(sName, -1);
		//if (sArrMaterials.find(sMaterial, -1)==-1)//Filter the material Names
		//{
			if (nLocation==-1)
			{
				strTSLNames.append(sName);
			}
		//}
	}
}

if (strTSLNames.length()>0)
{
	sTitle="Metal Plates";
	dp.draw(sTitle,ptDraw,_XW,_YW,1,-1);
	ptDraw=ptDraw-_YW*(dTxtH*1.5);
}


for (int t=0; t<strTSLNames.length(); t++)
{
	String sGroupName=strTSLNames[t];
	TslInst arTSL[0];

	// build lists of items to display
	int nNum = 0; // number of different items; make sure nNum is always the size of the arrays
	int arCount[0]; // counter of equal

	String arPos[0]; // posnum
	String arName[0]; // width
	
	double dTxtLCount=0;
	double dTxtLPos=0;
	double dTxtLName=0;
	
	for (int m=0; m<TSLToWork.length(); m++)
	{
		Map mapSub = TSLToWork[m].map().getMap("TSLBOM");
		String sTSLName = mapSub.getString("Name");
		
		if (sTSLName==sGroupName)
		{
			arTSL.append(TSLToWork[m]);
		}
	}// End Map Beams Loop
	
	//reportNotice("\n"+sGroupName+" "+arSheet.length());
	
	for (int i=0; i<arTSL.length(); i++)
	{
		// loop over list items
		int bNew = TRUE;
		TslInst TSL = arTSL[i];
		for (int l=0; l<nNum; l++)
		{
			String strPos = String(TSL.posnum());
			if (strPos=="-1") strPos = "";

			Map mapSub = TSL.map().getMap("TSLBOM");
			String sTSLName = mapSub.getString("Name");
			int nQty = mapSub.getInt("Qty");
	
			if ( (sTSLName==arName[l]))
			{
				bNew = FALSE;
				arCount[l]+=nQty;
				break; // out of inner for loop, we have found the equal one
			}
		}
		if (bNew)
		{ // a new item for the list is found
			String strPos = String(TSL.posnum());
			if (strPos=="-1") strPos = "";

			Map mapSub = TSL.map().getMap("TSLBOM");
			String sTSLName = mapSub.getString("Name");
			int nQty = mapSub.getInt("Qty");
			
			arCount.append(nQty );
			arName.append(sTSLName);
			arPos.append(strPos);

			//Check the space needed for the table
			double dAux=dp.textLengthForStyle("Amount", sDimStyle);
			if (dTxtLCount < dAux)
				dTxtLCount = dAux;
			dAux=dp.textLengthForStyle(strPos, sDimStyle);
			if (dTxtLPos < dAux)
				dTxtLPos= dAux;
			dAux=dp.textLengthForStyle(sTSLName, sDimStyle);
			if (dTxtLName < dAux)
				dTxtLName = dAux;

			nNum++;
		}
	}	
	
	if (arTSL.length()>0)
	{
		//The information of that Group is ready to display
		//Display the Title of the Group
		dp.draw(sGroupName,ptDraw,_XW,_YW,1,-1);
		ptDraw=ptDraw-_YW*(dTxtH*1.5);
		Point3d ptBaseLine=ptDraw;
		//Check if the title is not bigger than the text on the columns
		
		double dAux=dp.textLengthForStyle("PosNum", sDimStyle);
		if (dTxtLPos < dAux)
			dTxtLPos= dAux;
		

		//Display the Title of each column
		dp.draw("Posnum",ptBaseLine,_XW,_YW,1,-1);
		ptBaseLine=ptBaseLine+_XW*(dTxtLPos+U(dOffset));

		dp.draw("Name",ptBaseLine,_XW,_YW,1,-1);
		ptBaseLine=ptBaseLine+_XW*(dTxtLName+U(dOffset));

		dp.draw("Amount",ptBaseLine,_XW,_YW,1,-1);
		ptBaseLine=ptBaseLine+_XW*(dTxtLCount+U(dOffset));

		ptDraw=ptDraw-_YW*(dTxtH*1.5);
				
		for (int d=0; d<arPos.length(); d++)
		{
			ptBaseLine=ptDraw;

			//Display the Values of each row
			dp.draw(arPos[d],ptBaseLine+_XW*(dTxtLPos*.3),_XW,_YW,1,-1);
			ptBaseLine=ptBaseLine+_XW*(dTxtLPos+U(dOffset));
	
			dp.draw(arName[d],ptBaseLine,_XW,_YW,1,-1);
			ptBaseLine=ptBaseLine+_XW*(dTxtLName +U(dOffset));
	
			dp.draw(arCount[d],ptBaseLine+_XW*(dTxtLCount*.45),_XW,_YW,1,-1);
			ptBaseLine=ptBaseLine+_XW*(dTxtLCount+U(dOffset));
	
			ptDraw=ptDraw-_YW*(dTxtH*1.5);

		}
		ptDraw=ptDraw-_YW*(dTxtH*1.5);
		
	}
}//End loop throw all levels





#End
#BeginThumbnail


#End
