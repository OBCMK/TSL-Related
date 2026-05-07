#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
12.11.2008  -  version 1.8

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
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
* --------------------------------
*
* Created by: Roberto Hallo, rh@hsb-cad.com, Date: 2007/Nov/30, Version:1.0
* Author: Roberto Hallo, rh@hsb-cad.com, Date: 2007/Dic/04, Version:1.1
* Author: Roberto Hallo, rh@hsb-cad.com, Date: 2007/Dic/10, Version:1.2
* Author: Roberto Hallo, rh@hsb-cad.com, Date: 2007/Dic/11, Version:1.3
* Author: Roberto Hallo, rh@hsb-cad.com, Date: 2007/Dic/19, Version:1.4
* Author: Roberto Hallo, rh@hsb-cad.com, Date: 2007/Dic/20, Version:1.5
* Author: Alberto Jena, aj@hsb-cad.com, Date: 2008/June/27, Version:1.6
*
* Modified by: Alberto Jena (aj@hsb-cad.com)
* date: 17.09.2008
* version 1.7: Add the Gap around the openings when they have.
*
* date: 12.11.2008
* version 1.8: The origin point of the dimension now is base on the origin of the beams, not the origin of the element.
*/


//Units
U(1,"mm");


String strStartEnd[]={T("Start"),T("End"), T("Center"), T("None")};
PropString strShowDim (0,strStartEnd,T("Show Left Dimension List"));
int nStartEnd=strStartEnd.find(strShowDim);
PropDouble dTextY (0, U(5), T("List Spacing"));
PropDouble dDistList (1, U(300), T("X Offset for List"));
PropDouble dDistListY (2, U(0), T("Y Offset for List"));
PropInt nColumn (1, 20, T("Number of Items per column"));
PropString sDimLayout(1,_DimStyles,T("Dim Style"));
PropInt nColor(0,5,T("Sheet Color")); 
PropDouble dFactor (3, U(800), T("Weight coeficient (kg/m3)"));
String strStartEndBot []={T("Start"),T("End"), T("Center")};
PropString strShowDimBot (2,strStartEndBot,T("Show Bottom Dimension"));
int nStartEndBot=strStartEndBot.find(strShowDimBot);
String strYesNo[]={T("Yes"),T("No")};
PropString strYesNoDim (3,strYesNo,T("Show Diagonal Dimension"));
int nYesNo=strYesNo.find(strYesNoDim );
PropString strYesNoSheet (4,strYesNo,T("Show Diagonal for Sheets"));
int nYesNoSheet=strYesNo.find(strYesNoSheet );
PropString sFilterBC(5,"",T("Filter sheets with material"));
PropDouble dOffsetOp (4, U(300), T("Offset Openind Dim Line"));
PropDouble dOffsetEl (5, U(500), T("Offset Element Dim Line"));

String sArYesNo[] = {T("No"), T("Yes")};
PropString sYesNoBm (6,sArYesNo,T("Show Beam Dim"),1);
int nYesNoBm = sArYesNo.find(sYesNoBm, 1);

String sShortLong[] = {T("Long Side"), T("Short Side")};
PropString strShortLong (7,sShortLong,T("Dimension From"),0);
int bLongShort = sShortLong.find(strShortLong, 0);

PropDouble dDimOffBM(6,U(150),T("Offset Beams Dim Line"));

PropString sYesNoAngle (8,sArYesNo,T("Dim Angle TopPlate"),0);
int nYesNoAngle = sArYesNo.find(sYesNoAngle, 0);

if(_bOnInsert)
{
	_Viewport.append(getViewport(T("Select a viewport")));
	
	showDialog();
	
	return;

}//end bOnInsert

setMarbleDiameter(U(0.1));

if( _Viewport.length() == 0 ){
	eraseInstance();
	return;
}

	Viewport vp = _Viewport[0];

	CoordSys ms2ps = vp.coordSys();

	CoordSys ps2ms = ms2ps; ps2ms.invert();

	Element el = vp.element();
	if( !el.bIsValid() )return;

	//Element vectors
	CoordSys csEl=el.coordSys();
	Vector3d vx = csEl.vecX();
	Vector3d vy = csEl.vecY();
	Vector3d vz = csEl.vecZ();
	Point3d ptOrgEl=csEl.ptOrg();
	
	CoordSys coordvp = vp.coordSys();
	Vector3d VecY = coordvp.vecY();
	Vector3d VecX = coordvp.vecX();
	Vector3d VecZ = coordvp.vecZ();
	
	Beam bmAll [] = el.beam();
	if (bmAll.length()<1)
		return;
		
	Beam arBmVer [] = vx.filterBeamsPerpendicularSort(bmAll);
	Beam arBmHor [] = vy.filterBeamsPerpendicularSort(bmAll);
	
	//Removing the turned beams
	for(int i = 0; i<arBmVer.length(); i++)
	{
		if(arBmVer[i].dD(vz) < arBmVer[i].dD(vx))
		{
			arBmVer.removeAt(i);
			i--;
		}
	}
	
	//Store the viewport scale
	double dDispScale = ps2ms.scale();
	Display disp(-1);
	disp.dimStyle(sDimLayout, ps2ms.scale());
	//disp.dimStyle(sDimLayout);
	
	//DimLine
	DimLine dml (ptOrgEl, vx, vy);
	
//Beam Point List on X -------------------------------------
	//Type of dim collection for List
	
	int nType = _kLeft;
	
	if(nStartEnd == 1)
		nType = _kRight;
	if(nStartEnd == 2)
		nType = _kCenter;
	


	
	//Element Height
	Line lnElOrg (ptOrgEl, vy);
	Line lnX (ptOrgEl, vx);
	Point3d ptAllVertices [0];
	
	//Wall Volume
	double dElVol;
	for(int i = 0; i<bmAll.length(); i++)
	{
		ptAllVertices.append(bmAll[i].realBody().extremeVertices(-vy));
		dElVol += bmAll[i].volume();
	}
	
	//Find the Start of the element base on the beams
	Point3d ptStartElAll[] = lnX.projectPoints(ptAllVertices);
	ptStartElAll = lnX.orderPoints(ptStartElAll);
	Point3d ptStartEl=ptStartElAll[0];
	
	Point3d ptToHeight [] = lnElOrg.projectPoints(ptAllVertices);
	ptToHeight = lnElOrg.orderPoints(ptToHeight);
	
	double dElHeigth = vy.dotProduct(ptToHeight[ptToHeight.length()-1] - ptToHeight[0]);//Element Height
	
	//Point where be displayed the list
	Point3d ptToDisp = ptOrgEl + vy*(dElHeigth+dDistListY) - vx*dDistList;//RH 2007-12-19
	ptToDisp.transformBy(ms2ps);
	Point3d ptAux = ptToDisp;
	

	
	//Display the dimensions at the left side
	int nCon = 1;
	int nRow =0;//control the columns
	

	
	if (nStartEnd!=3)
	{
		//Collect Dim Points
		Point3d ptDim [] = dml.collectDimPoints(arBmVer, nType);
		//ptDim=lnX.projectPoints(ptDim);
		//ptDim=lnX.orderPoints(ptDim);
		
		for(int i =0; i<ptDim.length(); i++)
		{
			if(i >(nColumn*nCon)-1 )
			{
				ptToDisp = ptAux + _XW*U(10)*nCon;
				nCon++;
				nRow=0;
			}//end if
			
			double dDist = abs(vx.dotProduct(ptStartEl - ptDim[i]));
			int nDist = dDist;
	
			disp.draw(nDist, ptToDisp - _YW*dTextY *nRow, _XW , _YW, 1,1);
			nRow++;
			
		}//next i
	}

//Beams location of last point-------------------------------------
	
	//Body to intersect all bottom plates
	Body bdBotInter (arBmHor[0].ptCen(), vx,vy,vz, U(10000), U(25), U(25), 1, 1,-1);

	//all bottom plates
	Beam bmBots [] = bdBotInter.filterGenBeamsIntersect(arBmHor);
	
	if(bmBots.length() < 1)//2007-12-20
	{
		reportMessage("\n"+T("The Wall has no bottom plates"));
		return;
	}
	
	bmBots = vy.filterBeamsPerpendicularSort(bmBots);
	
	Beam bmVer [0];

	for(int i = 0; i< bmBots.length(); i++)
	{
		for(int j = 0; j < arBmVer.length(); j++ )
		{
			if(arBmVer[j].hasTConnection(bmBots[i], U(2), TRUE))
			
				bmVer.append(arBmVer[j]);
						
		}//next j
		
	}//next i
	
	
	Beam arBmaux[0];
	//Point3d ptVerBot [0];
	Beam bmToDim [0];
	for(int i =0; i<bmVer.length()-1; i++)
	{
		if(arBmaux.length()==0)
		{
		arBmaux.append(bmVer[i]);
		}
      	
		if(abs(el.vecX().dotProduct(bmVer[i].ptCen() - bmVer[i+1].ptCen())) <= bmVer[i].dD(el.vecX())*.5 +  bmVer[i+1].dD(el.vecX())*.5 +U(1) && i < bmVer.length()-2)
		{
			arBmaux.append(bmVer[i+1]);
		
			if( abs(el.vecX().dotProduct(bmVer[i+1].ptCen() - bmVer[i+2].ptCen())) <= bmVer[i+1].dD(el.vecX()) + U(1,"mm") && i == bmVer.length()-3)
			arBmaux.append(bmVer[i+2]);
		
			continue;
		}
		else 
		{
			if(arBmaux.length() >=2)
				bmToDim.append(arBmaux[0]);
					
			else
				bmToDim.append(bmVer[i]);
			
			
			if(i == bmVer.length()-2)
				bmToDim.append(bmVer[bmVer.length()-1]);

			arBmaux.setLength(0);
			continue;
		
		}
		
	}
	
	
	//Type of dim 
	int nTypeBot = _kLeft;
	
	if(nStartEndBot == 1)
		nTypeBot = _kRight;
	if(nStartEndBot == 2)
		nTypeBot = _kCenter;

	
	DimLine dlBot (ptOrgEl, vx, vy);
	Point3d ptVerBot[] = dlBot.collectDimPoints(bmToDim, nTypeBot);

	//ptVerBot=lnX.projectPoints(ptVerBot);
	//ptVerBot=lnX.orderPoints(ptVerBot);

	int nLast=0;
	for(int i = 0; i<ptVerBot.length(); i ++)
	{
		PLine plDimBmLast;//line of dimension
		Point3d ptPs = ptVerBot[i];//point to display the dimension
		ptPs.transformBy(ms2ps);
		
		//Displaying the value
		nLast = abs(vx.dotProduct(ptStartEl - ptVerBot[i]));
		disp.draw(nLast, ptPs- _YW*U(15),  _YW, -_XW, 1,1.4 );
			
		//Displaying the polyline
		plDimBmLast.addVertex(ptPs- _YW*U(15));
		plDimBmLast.addVertex(ptPs- _YW*U(5));
		disp.draw(plDimBmLast);

	}//next i

//Show the beams code (J or C)

	String strVer [0];//array of codes

	for(int i =0; i< bmVer.length(); i++)
		strVer.append("S");
	
	int nBmType [] ={_kSFSupportingBeam, _kCrippleStud, _kSFJackUnderOpening };
	String strToType [] = {"C", "C", "J"};
	

	
	for(int i =0; i< bmVer.length(); i++)
	{
		int nLoc = nBmType.find(bmVer[i].type(), -1);
		if(nLoc !=-1)
			strVer[i]= strToType [nLoc];
			
	}//next i
	
	Point3d ptShowCode [0];//location point to display the codes
	
	ptShowCode  = dml.collectDimPoints(bmVer, _kCenter);//collect all display points
	for(int i = 0; i<ptShowCode.length(); i++)
	{
		Point3d ptAuxi = ptShowCode[i] - vy*U(80);
		ptAuxi.transformBy(ms2ps);
		
		disp.draw(strVer[i], ptAuxi, _XW, _YW,0,-.5);
	}//next i

//Bottom plates dimensions-------------------------------------
	
	//Points to be dimensioned
	Point3d ptIniBot [] = bmBots[0].envelopeBody().extremeVertices(vx);
	Point3d ptFinBot [] = bmBots[bmBots.length()-1].envelopeBody().extremeVertices(-vx);
	
	DimLine dmBot (ptIniBot [0]- vy*U(550) , vx, vy);
	
	Dim dimBot (dmBot, ptIniBot [0], ptFinBot [0]);
	dimBot.transformBy(ms2ps);
	
	disp.draw(dimBot);
	
	Point3d ptTxtEl=ptFinBot[0]- vy*U(550);
	ptTxtEl.transformBy(ms2ps);
	disp.draw("Element", ptTxtEl, _XW, _YW, 1.5, 0);

	
//Top sheets Dimension and Diagonal-------------------------------------

	// filter sheet with material//////////////////////
	String sFBC = sFilterBC + ";";
	String arSFBC[0];
	int nIndexBC = 0; 
	int sIndexBC = 0;
	
	while(sIndexBC < sFBC.length()-1)
	{
  		String sTokenBC = sFBC.token(nIndexBC);
  		nIndexBC++;
  		if(sTokenBC.length()==0)
		{
    			sIndexBC++;
    			continue;
  		}
  		sIndexBC = sFBC.find(sTokenBC,0);
  		sTokenBC.trimLeft();
  		sTokenBC.trimRight();
  		arSFBC.append(sTokenBC);
	}
	////////////////////////////////////////////////////////////
	
	//Collect all sheet	
	//Sheet shAll []= el.sheet(nZone);
	Sheet shAll []= el.sheet(), shToWork [0];
	for(int i =0; i<arSFBC.length(); i++)
	{
		for(int j =0; j<shAll.length(); j++)
		{
			if(arSFBC[i] == shAll[j].material())
			{
				shToWork.append(shAll[j]);
			}
		}

	}
	
	Point3d ptSheetTop = ptOrgEl + vy*dElHeigth;//reference point
	DimLine dmSheetTop (ptSheetTop+ vy*U(100), vx,vy);
	Line lnTopSheet (ptSheetTop+ vy*U(100), vx);
	Line lnElOrgX (ptOrgEl, vx);
	
	//if(shAll.length() > 0)
	if(shToWork.length() > 0)
	{
		//Top sheets Dimension
		//Point3d ptSheetToDim [] = dmSheetTop.collectDimPoints(shAll, _kLeftAndRight);
		Point3d ptSheetToDim [] = dmSheetTop.collectDimPoints(shToWork, _kLeftAndRight);
				
		ptSheetToDim = lnTopSheet.projectPoints(ptSheetToDim);
		ptSheetToDim = lnTopSheet.orderPoints(ptSheetToDim, U(1));
		
		Dim dmSheetTop (dmSheetTop,ptSheetToDim ,"<>","<>",_kDimDelta );
		dmSheetTop.transformBy(ms2ps);
		disp.draw(dmSheetTop);
		
		Point3d ptTxt=ptSheetToDim[ptSheetToDim.length()-1];
		ptTxt.transformBy(ms2ps);
		disp.draw("Sheet", ptTxt, _XW, _YW, 1.5, 0);
		
		//Sheet Diagonal
		Plane plSheet (ptOrgEl, vz);
		//for (int i=0; i<shAll.length(); i++)
		Display dp (-1);
		dp.color(nColor);
		for (int i=0; i<shToWork.length(); i++) 
		{
 			 // loop over list items
  			//Sheet sh = shAll[i];
			Sheet sh = shToWork[i];
			
			//Showing the shapes of the sheets
			//Body bdSheet = shToWork[i].realBody();
			Body bdSheet = sh.realBody();
			PlaneProfile plSheet = bdSheet.shadowProfile(plSheet);
			PLine plSheets [] = plSheet.allRings();
			PLine plnSheet = plSheets[0];
			PLine plEnv = plnSheet;
			
			plnSheet.transformBy(ms2ps);
			dp.draw(plnSheet);
			
    			Point3d ptEnv[] = plEnv.vertexPoints(1);

  			for (int j=0;j<ptEnv.length();j++)
				ptEnv[j].transformBy(ms2ps);
				
			////////////////////////////////////// RH 2007-12-19	
			double dTol = U(1);
			Point3d ptMin, ptMax;
			for (int j=0;j<ptEnv.length();j++)
			{
				for(int k = 1; k <ptEnv.length();k++)
				{
					Vector3d vecUno (ptEnv[k] - ptEnv[j]);
					vecUno.normalize();

					if(abs(vecUno.dotProduct(ptEnv[k] - ptEnv[j])) > dTol)
					{
						ptMin = ptEnv[j];
						ptMax = ptEnv[k];
						dTol = abs(vecUno.dotProduct(ptEnv[k] - ptEnv[j]));
					}
					
				}
			}
			/////////////////////////////////////////////
						
			PLine plDia(ptMin,ptMax);	
			//String sLineStyle="DASHED";
			String sLineStyle="ACAD_ISO10W100";
			Display dispSheet (-1);
			dispSheet.lineType(sLineStyle);
			dispSheet.color(-1);
			if(!nYesNoSheet)
				dispSheet.draw(plDia);
		
		}//next i
			
	}
	
	disp.color(-1);


//Openings-------------------------------------

	Opening opA [] = el.opening();
	OpeningSF opAll[0];
	
	for (int i=0; i<opA.length(); i++)
	{
		OpeningSF op = (OpeningSF) 	opA[i];
		if (op.bIsValid())
		{
			opAll.append(op);
		}
	}
	
	Point3d ptAllVerticesX [0];
	//for(int i = 0; i<bmAll.length(); i++) //AJ
		ptAllVerticesX.append(ptAllVertices); //AJ

	ptAllVerticesX = lnElOrgX.projectPoints(ptAllVerticesX);
	ptAllVerticesX = lnElOrgX.orderPoints(ptAllVerticesX);
	
	Point3d ptToDimOp [0];//Points to Dim Horizontal
	ptToDimOp.append(ptStartEl);
	ptToDimOp.append(ptAllVerticesX [ptAllVerticesX.length()-1 ]);
	
	DimLine dlOp (ptOrgEl + vy*dElHeigth*.75, vx,vy);
	
	if(opAll.length() > 0)
	{	
		Line lnOp (ptOrgEl + vy*dElHeigth*.75, vx);
		for(int i = 0; i<opAll.length(); i++)
		{
			//Horizontal
			PLine plOp = opAll[i].plShape();
			Point3d ptOp [] = plOp.vertexPoints(TRUE);
						
			ptOp = lnOp.projectPoints(ptOp);
			ptOp = lnOp.orderPoints(ptOp);
			
			ptToDimOp.append(ptOp[0]-vx*opAll[i].dGapSide());
			ptToDimOp.append(ptOp[ptOp.length()-1]+vx*opAll[i].dGapSide());
							
		}//next i
		
		ptToDimOp = lnOp.projectPoints(ptToDimOp);
		ptToDimOp = lnOp.orderPoints(ptToDimOp);
		
		Dim dmOp (dlOp, ptToDimOp,"<>","<>",_kDimDelta );
		dmOp.transformBy(ms2ps);
		disp.draw(dmOp);
		
		//Vertical
		for(int i = 0; i<opAll.length(); i++)
		{
			PLine plOp = opAll[i].plShape();
			Point3d ptOp [] = plOp.vertexPoints(TRUE);
		
			ptOp = lnElOrgX.projectPoints(ptOp);
			ptOp = lnElOrgX.orderPoints(ptOp);
			
			DimLine dlOpVer (ptOp[ptOp.length()-1] - vx*U(75), vy,-vx);
			Line lnOpVer (ptOp[ptOp.length()-1] - vx*U(75), vy);
			
			PLine plOpVer = opAll[i].plShape();
			Point3d ptOpVer [] = plOpVer.vertexPoints(TRUE);
		
			ptOpVer = lnOpVer.projectPoints(ptOpVer );
			ptOpVer = lnOpVer.orderPoints(ptOpVer );
			
			Point3d ptToDimOpVer [0];
			ptToDimOpVer.append(ptStartEl);
			ptToDimOpVer.append(ptOpVer [0] - vy * opAll[i].dGapBottom());
			ptToDimOpVer.append(ptOpVer [ptOp.length()-1] + vy * opAll[i].dGapTop() );
			
			ptToDimOpVer =  lnOpVer.projectPoints(ptToDimOpVer);
			ptToDimOpVer =  lnOpVer.orderPoints(ptToDimOpVer);
			
			Dim dmOpVer (dlOpVer , ptToDimOpVer ,"<>","<>",_kDimDelta );
			dmOpVer.transformBy(ms2ps);
			disp.draw(dmOpVer );
		
		}//next i
			
	}//end if


//Dimension for Blockings-------------------------------------

	DimLine dlBlock ( ptFinBot [0]+ vx*U(200), vy,-vx);
	Line lnBlocking ( ptFinBot [0]+ vx*U(200), vy);
	Point3d ptToDimBlock [0];
	ptToDimBlock.append(ptStartEl);
	int nConf = 0;

	for(int i = 0; i<bmAll.length(); i++)
	{
		if(bmAll[i].type() == _kSFBlocking)
		{
			Body bdBlock = bmAll[i].envelopeBody();
			Point3d ptExt [] = bdBlock.extremeVertices(-vy);
			ptToDimBlock.append(ptExt [0]);
			nConf =1;
			
		}//end if
	
	}//next i

	if(nConf==1)
	{
		ptToDimBlock = lnBlocking.projectPoints(ptToDimBlock);
		ptToDimBlock = lnBlocking.orderPoints(ptToDimBlock,U(1));

		Dim dmBlock (dlBlock, ptToDimBlock,"<>","<>",_kDimDelta );
		dmBlock.transformBy(ms2ps);
		disp.draw(dmBlock);
	}//end if

//Dimension for Lintols-------------------------------------

	DimLine dlLint ( ptFinBot [0]+ vx*dOffsetOp, vy,-vx);
	Line lnLint (ptFinBot [0]+ vx*dOffsetOp, vy);
	Point3d ptToDimLint [0];
	ptToDimLint.append(ptStartEl);
	int nConfH = 0;
	
	for(int i = 0; i<bmAll.length(); i++)
	{
		if(bmAll[i].type() == _kHeader)
		{
			Body bdLint = bmAll[i].envelopeBody();
			Point3d ptExt [] = bdLint.extremeVertices(vy);
			ptToDimLint.append(ptExt [0]);
			nConfH = 1;
											
		}//end if
				
	}//next i

	if(nConfH > 0)
	{
		ptToDimLint = lnLint.projectPoints(ptToDimLint );
		ptToDimLint = lnLint.orderPoints(ptToDimLint, U(1));

		Dim dmLint (dlLint, ptToDimLint ,"<>","<>",_kDimDelta );
		dmLint.transformBy(ms2ps);
		disp.draw(dmLint);
		
		Point3d ptTxt=ptToDimLint[ptToDimLint.length()-1];
		ptTxt.transformBy(ms2ps);
		disp.draw("Opening", ptTxt, _YW, -_XW, -1.2, -1.5);

				
	}//end if
	
//Display Lintols description-------------------------------------

	for(int i =0; i< opAll.length(); i++)
	{
		OpeningSF op= (OpeningSF) opAll[i];
		if (!op.bIsValid())
			continue;
		PLine plOp = opAll[i].plShape();
		Body bdOp(plOp, vz*U(300), 0);
		bdOp.transformBy(vy*U(200));
		Beam bmInter [] = bdOp.filterGenBeamsIntersect(bmAll);
		Beam bmLint[0];
		int nCount =0;
		double dBmLinW, dBmLinH, dBmLinL;
		
		String strOpDescTop=op.constrDetailTop();
		
		for(int j=0; j<bmInter.length(); j++)
		{
			if(bmInter[j].type() == _kHeader)
			{
				bmLint.append(bmInter[j]);
				nCount ++;
				dBmLinW = bmInter[j].dD(vz);
				dBmLinH = bmInter[j].dD(vy);
				dBmLinL = bmInter[j].dL();
			}
		}//next j
		
		if(nCount > 0)
		{
			Point3d ptDispLint = bmLint[0].ptCen();
	
			ptDispLint.transformBy(ms2ps);
			disp.draw(nCount + "/"+ dBmLinW+ "x" + dBmLinH+ "x"  + dBmLinL, ptDispLint,  _XW,_YW, 0,-14);

		}//end if
		
	}//next i	
		
//Wall Height Dimension -------------------------------------

	DimLine dlWall ( ptFinBot [0]+ vx*dOffsetEl, vy,-vx);
	Line lnWall (ptFinBot [0]+ vx*dOffsetEl, vy);
	Point3d ptToDimWallH [0];
	ptToDimWallH.append(ptStartEl);
	ptToDimWallH.append( ptToHeight[ptToHeight.length()-1]);
	
	ptToDimWallH = lnWall.projectPoints(ptToDimWallH);
	ptToDimWallH = lnWall.orderPoints(ptToDimWallH);
	
	Dim dmWall (dlWall, ptToDimWallH, "<>","<>",_kDimDelta );
	dmWall.transformBy(ms2ps);
	disp.draw(dmWall);
	
	Point3d ptTxt=ptToDimWallH[ptToDimWallH.length()-1];
	ptTxt.transformBy(ms2ps);
	disp.draw("Element", ptTxt, _YW, -_XW, -1.2, -1.5);

	
//Wall definition-------------------------------------

	String strWallDes = el.definition();
	Point3d ptDefi = ptFinBot [0] + vy*(abs(vy.dotProduct((ptSheetTop+ vy*U(400)) - ptOrgEl)));
	
	int nBmW = el.dBeamHeight();
	int nElW = el.dBeamWidth();
	int nElWeight = dFactor * dElVol /1000000000;
	
	ptDefi.transformBy(ms2ps);
	disp.draw(strWallDes + " " + nBmW + "x" + nElW + " (" + nElWeight + " kg)", ptDefi,  _XW,_YW, -1,0);

//Nailing descrption-------------------------------------

	Point3d ptNail = ptIniBot [0] - vy*U(750) ;
	ptNail.transformBy(ms2ps);
	
	if(shAll.length() == 0)
		disp.draw("Cladding Nailing: N/A", ptNail,  _XW,_YW, 1,0);
	else
		disp.draw("Cladding Nailing: ", ptNail,  _XW,_YW, 1,0);
		
//Show Diagonal of Wall -------------------------------------
	
	Plane pn(ptOrgEl, vz);

	// get PP
	 PlaneProfile pp(pn);
	 PlaneProfile ppContour(pn);
	 PlaneProfile ppAllBm[0];
   
	 for (int i = 0 ; i < bmAll.length(); i++){
	  Body bd=bmAll[i].realBody();
	  PlaneProfile ppBm(pn);
	  PlaneProfile ppBmContour(ppBm);
	  ppBm = bd.shadowProfile(pn);
	  ppAllBm.append(ppBm);
	  ppBmContour= bd.shadowProfile(pn);
	  ppBmContour.shrink(-U(5));
	  ppContour.unionWith(ppBmContour);
	  }
  
	  ppContour.shrink(U(5));
  
	// find outer contour
	 PLine plContour, plAllContour[0];
	 plAllContour = ppContour.allRings();
 
	 for (int i = 0 ; i < plAllContour.length(); i++)
	  if (plAllContour[i].area() > plContour.area())
	   plContour = plAllContour[i];
	 
	 ppContour = PlaneProfile(plContour);
	 ppContour.vis(1); 
  

	PLine plElement=plContour;
	
	Point3d ptExtEle[] =plElement.vertexPoints(TRUE); 
	Point3d ptMit;
	ptMit.setToAverage(ptExtEle);
	
 	Point3d ptStart1,ptStart2,ptEnd1,ptEnd2;
	double dDistance1, dDistance2;
 	PLine plDiag1, plDiag2;

	 if(ptExtEle.length()>2)//If element is not a triangle
	{
  		for(int j=0; j<ptExtEle.length();j++)
		{
  		 	for(int k=0; k<ptExtEle.length();k++)
			{
   				 if((ptExtEle[j]-ptExtEle[k]).length()>dDistance1
   				&&k!=j
   				&&(k-j)!=1
  				&&(j-k)!=1)
   				{
     					dDistance1=(ptExtEle[j]-ptExtEle[k]).length();
   			 		ptStart1=ptExtEle[j];
     					ptEnd1=ptExtEle[k];
   				}
     
  			}
 		}
		
		//Display vectors
		Vector3d vecXDiag (ptEnd1 - ptStart1);
		vecXDiag.normalize();
		Vector3d vecYDiag = vz.crossProduct(vecXDiag);
		vecYDiag.normalize();
		
		if(vy.dotProduct(vecYDiag)< 0)
			vecYDiag = - vecYDiag;
			
		if(vx.dotProduct(vecXDiag)< 0)
			vecXDiag = - vecXDiag;
		
		DimLine dlDiagonal ( ptStart1, vecXDiag ,vecYDiag );
		Dim dimDiagonal (dlDiagonal, ptStart1, ptEnd1);
		dimDiagonal.transformBy(ms2ps);
		
		if(!nYesNo)
			disp.draw(dimDiagonal);
		
	}
	
	
//Angled Dimension
	Vector3d vecAngle[0];
	int nAngle=FALSE;
	Point3d ptAngled[0];
	for (int i=0; i<ptExtEle.length(); i++)
	{
		int iN = i==ptExtEle.length()-1 ? 0 : i+1;
		
		if (!((ptExtEle[i]-ptExtEle[iN]).isParallelTo(vx) || (ptExtEle[i]-ptExtEle[iN]).isParallelTo(vy)))
		{
			nAngle=TRUE;
			ptAngled.append(ptExtEle[i]);
			ptAngled.append(ptExtEle[iN]);
		}
	}
	
	for(int i=0; i<ptAngled.length(); i++ )
	{
		Point3d ptAux1=ptAngled[i];
		ptAux1.transformBy(ms2ps);
		ptAux1.vis(i);
	}
	for(int i=0; i<ptAngled.length()-2; i+=2 )
	{
		if (ptAngled.length()>2)
		{
			Vector3d vecLin (ptAngled[i]-ptAngled[i+1]);
			vecLin.normalize();
			Vector3d vecNext (ptAngled[i+2]-ptAngled[i+3]);
			vecNext.normalize();
			double asd = abs(vecLin.dotProduct(vecNext));
		  	if (abs(vecLin.dotProduct(vecNext))>0.99)
			{
			   	ptAngled.removeAt(i+2);
 				ptAngled.removeAt(i+1);
 			 	i -= 2;
			} 
		}
		
	}
	

	
	for (int i=0; i<ptAngled.length()-1; i+=2)
	{
		Vector3d vecDirection=ptAngled[i+1]-ptAngled[i];
		vecDirection.normalize();
		Point3d ptToDim[0];
		if (vecDirection.dotProduct(vx)<0)
		{
			vecDirection=-vecDirection;
			ptToDim.append(ptAngled[i+1]);
			ptToDim.append(ptAngled[i]);
			
		}
		else
		{
			ptToDim.append(ptAngled[i]);
			ptToDim.append(ptAngled[i+1]);
		}
		
		Vector3d vecOffset=vecDirection.crossProduct(el.vecZ());

		if (vy.dotProduct(vecOffset)<0)
			vecOffset=-vecOffset;
				
		
		
		
		Point3d ptAux1=ptAngled[i];
		Point3d ptAux2=ptAngled[i+1];
		ptAux1.transformBy(ms2ps);
		ptAux2.transformBy(ms2ps);
		ptAux1.vis(1);
		ptAux2.vis(1);
		
		DimLine dimLine(ptAngled[i]+vecOffset*dDimOffBM, vecDirection, vecOffset);
		Dim dim(dimLine, ptToDim, "<>", "<>", _kDimDelta);
		dim.transformBy(ms2ps);
		disp.draw(dim);

		/*
		Point3d ptDim[0];
		Vector3d vecDim = _XW;
		DimLine dlAngled;
		if(vy.dotProduct(ptAngled[i] - ptOrgEl) < vy.dotProduct(ptAngled[i+1] - ptOrgEl))
		{
			ptDim.append(ptOrgEl);
			ptDim.append(ptAngled[i]);
			
			if(vx.dotProduct( ptAngled[i] - ptMit) < 0 )
			{
				vecDim = -_XW;
				DimLine dlAngledAux(ptOrgEl+vecDim *U(200), vy, -vx);
				dlAngled = dlAngledAux;
			}
			else
			{
				ptDim = lnBlocking.projectPoints(ptDim);
				DimLine dlAngledAux(ptFinBot [0] +vecDim *U(200), vy, -vx);
				dlAngled = dlAngledAux;
			}
			
		}
		else 
		{
			ptDim.append(ptOrgEl);
			ptDim.append(ptAngled[i+1]);
			if(vx.dotProduct( ptAngled[i+1] - ptMit) < 0 )
			{
				vecDim = -_XW;
				DimLine dlAngledAux(ptOrgEl+vecDim *U(200), vy, -vx);
				dlAngled = dlAngledAux;

			}
			else
			{
				ptDim = lnBlocking.projectPoints(ptDim);
				DimLine dlAngledAux(ptFinBot [0] +vecDim *U(200), vy, -vx);
				dlAngled = dlAngledAux;

			}
			
		}//end if
		
		//DimLine dlAngled(ptOrgEl+vecDim *U(200), vy, -vx);
		// dimline
		Dim dimAngled (dlAngled, ptDim, "<>",  "<>", _kDimDelta, _kDimNone);
		dimAngled.setDeltaOnTop(TRUE);

		dimAngled.transformBy(ms2ps);
		disp.draw(dimAngled);
		*/
			
	}//next i
	
	///////////////////////////
	//Dimension the vertical Beams
	Beam bmFemale[0];
	for (int i=0; i<bmAll.length(); i++)
	{
		if (bmAll[i].type()==_kSFAngledTPLeft)
		{
			bmFemale.append(bmAll[i]);
		}
		else if (bmAll[i].type()==_kSFAngledTPRight)
		{
			bmFemale.append(bmAll[i]);
		}
	}
	
	Beam bmToDimAngle[0];
	for (int i=0; i<bmAll.length(); i++)
	{
		for (int j=0; j<bmFemale.length(); j++)
		{
			if (bmAll[i].vecX().isPerpendicularTo(vx) && bmAll[i].hasTConnection(bmFemale[j], 0.1, TRUE))
			{
				bmToDimAngle.append(bmAll[i]);
			}
		}
	}
	
	if (nYesNoBm)
	{
		for (int i=0; i<bmToDimAngle.length(); i++)
		{
			Body bdBeam=bmToDimAngle[i].realBody();
			Point3d ptAux[]=bdBeam.extremeVertices(vy);
			Point3d ptH=ptAux[ptAux.length()-1];
			Point3d ptExt[]=bdBeam.allVertices();
			Point3d ptBmToDim[0];
			Line lnBm (bmToDimAngle[i].ptCen(), vy);
			ptExt=lnBm.projectPoints(ptExt);
			ptExt=lnBm.orderPoints(ptExt, U(1));
			
			Vector3d vecDirDim=vx;
			if (vx.dotProduct(bmToDimAngle[i].ptCen()-ptH)<0)
				vecDirDim=-vecDirDim;
			
			if (ptExt.length()<3)
				continue;
			
			ptBmToDim.append(ptExt[0]);
			
			if (bLongShort)
			{
				vecDirDim=-vecDirDim;
				ptBmToDim.append(ptExt[ptExt.length()-2]);
			}
			else
			{
				ptBmToDim.append(ptExt[ptExt.length()-1]);
			}
	
			
			// dimline
			DimLine dlBm(bmToDimAngle[i].ptCen()- vecDirDim*dDimOffBM, vy, -vx);
			Dim dimBeam (dlBm, ptBmToDim, "<>",  "<>", _kDimDelta,_kDimNone );
	
			if (vx.dotProduct(vecDirDim)>0)
				dimBeam.setDeltaOnTop(TRUE);
			else
				dimBeam.setDeltaOnTop(FALSE);
	
			dimBeam.transformBy(ms2ps);
			disp.draw(dimBeam);
		}
	}

//Dimension the Angle Top Plate and the Angle Bottom Plate
if (nYesNoAngle)
{
	Beam bmAngLeft[0];
	Beam bmAngRight[0];
	for (int i=0; i<bmAll.length(); i++)
	{
		if (bmAll[i].type()==_kSFAngledTPLeft)
		{
			bmAngLeft.append(bmAll[i]);
		}
		else if (bmAll[i].type()==_kSFAngledTPRight)
		{
			bmAngRight.append(bmAll[i]);
		}
	}
	
	for (int i=0; i<bmAngLeft.length(); i++)
	{
		Beam bm=bmAngLeft[i];
		Point3d ptCenter=bm.ptCen();
		Point3d ptToDimAng[0];
		Vector3d vecZBm=bm.vecD(_ZW);
		Vector3d vecXBm=bm.vecX();
		if (vecXBm.dotProduct(_ZW)<0)
			vecXBm=-vecXBm;
		Body bdBeam=bm.realBody();
		Point3d ptExt[]=bdBeam.allVertices();
		Point3d ptUp[0];
		Point3d ptDown[0];
		for (int j=0; j<ptExt.length();j++)
		{
			if (vecZBm.dotProduct(ptExt[j]-ptCenter)>0)
				ptUp.append(ptExt[j]);
			else
				ptDown.append(ptExt[j]);
		}
		Line lnUp (ptCenter, vecXBm);
		Line lnDown (ptCenter, -vecXBm);
		
		ptUp=lnDown.orderPoints(ptUp);

		ptDown=lnUp.orderPoints(ptDown);
		if (ptUp.length()>0 && ptDown.length()>0)
		{
			ptToDimAng.append(ptUp[0]);
			ptToDimAng.append(ptDown[0]);
		}
		ptUp[0].transformBy(ms2ps);
		ptDown[0].transformBy(ms2ps);
		ptUp[0].vis(1);
		ptDown[0].vis(1);

		if (ptToDimAng.length()>1)
		{
			DimLine dlBmAng(bm.ptCen()+ vecZBm*dDimOffBM, vecXBm, vecZBm);
			Dim dimBeamAng (dlBmAng, ptToDimAng, "<>",  "<>", _kDimDelta, _kDimNone);
			//dimBeam.setDeltaOnTop(TRUE);
			dimBeamAng.transformBy(ms2ps);
			disp.draw(dimBeamAng);
		}
	}
	for (int i=0; i<bmAngRight.length(); i++)
	{
		Beam bm=bmAngRight[i];
		Point3d ptCenter=bm.ptCen();
		Point3d ptToDimAng[0];
		Vector3d vecZBm=bm.vecD(_ZW);
		Vector3d vecXBm=bm.vecX();
		if (vecXBm.dotProduct(_ZW)<0)
			vecXBm=-vecXBm;
		Body bdBeam=bm.realBody();
		Point3d ptExt[]=bdBeam.allVertices();
		Point3d ptUp[0];
		Point3d ptDown[0];
		for (int j=0; j<ptExt.length();j++)
		{
			if (vecZBm.dotProduct(ptExt[j]-ptCenter)>0)
				ptUp.append(ptExt[j]);
			else
				ptDown.append(ptExt[j]);
		}
		Line lnUp (ptCenter, vecXBm);
		Line lnDown (ptCenter, -vecXBm);
		
		ptUp=lnDown.orderPoints(ptUp);

		ptDown=lnUp.orderPoints(ptDown);
		if (ptUp.length()>0 && ptDown.length()>0)
		{
			ptToDimAng.append(ptUp[0]);
			ptToDimAng.append(ptDown[0]);
		}
		ptUp[0].transformBy(ms2ps);
		ptDown[0].transformBy(ms2ps);
		ptUp[0].vis(1);
		ptDown[0].vis(1);

		if (ptToDimAng.length()>1)
		{
			DimLine dlBmAng(bm.ptCen()+ vecZBm*dDimOffBM, -vecXBm, vecZBm);
			Dim dimBeamAng (dlBmAng, ptToDimAng, "<>",  "<>", _kDimDelta, _kDimNone);
			//dimBeam.setDeltaOnTop(TRUE);
			dimBeamAng.transformBy(ms2ps);
			disp.draw(dimBeamAng);
		}
	}
}












#End
#BeginThumbnail













#End
