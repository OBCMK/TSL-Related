#Version 8
#BeginDescription
Modified by: Santiago Ramírez (sr@hsb-cad.com)
date:(7/Feb/2008) 
version 1.3

Modified by: Santiago Ramírez (sr@hsb-cad.com)
date:(20/Dec/2007) 
version 1.2 
comments: overlaping solved

Modified by: Santiago Ramírez (sr@hsb-cad.com)
date:(1/Sep/2006) 
version 1.1 
comments: first available version




v:1.0: initial version (10/Dec/2007) 
Author: Santiago Ramírez (sr@hsb-cad.com)
comments :  test version



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
Unit(1,"mm"); // script uses mm

////////////////////      ----------------robert props

String strStartEnd[]={T("|Start|"),T("|End|"), T("|Center|")};
PropString strShowDim (0,strStartEnd,T("|Show Left Dimension List|"));
int nStartEnd=strStartEnd.find(strShowDim);
PropDouble dTextY (0, U(200), T("|List Spacing|"));
//sr
PropDouble dDistBetList (1, U(10), T("Distance Between Columns"));
//

PropDouble dDistList (2, U(600), T("Distance for List form Wall edge"));

PropInt nColumn (1, 20, T("|Number of Items per column|"));
PropString sDimLayout(1,_DimStyles,T("|Dim Style|"));
PropInt nColor(0,5,T("|Sheet Color|")); 
PropDouble dFactor (3, U(800), T("|Weight coeficient (kg/m3)|"));
String strStartEndBot []={T("|Start|"),T("|End|"), T("|Center|")};
PropString strShowDimBot (2,strStartEndBot,T("|Show Bottom Dimension|"));
int nStartEndBot=strStartEndBot.find(strShowDimBot);
String strYesNo[]={T("|Yes|"),T("|No|")};
PropString strYesNoDim (3,strYesNo,T("|Show Diagonal Dimension|"));
int nYesNo=strYesNo.find(strYesNoDim );
String strYesNoS[]={T("|Yes|"),T("|No|")};
PropString strYesNoSheet (4,strYesNoS,T("|Show Diagonal for Sheets|"));
int nYesNoSheet=strYesNoS.find(strYesNoSheet );
PropString sFilterBC(5,"",T("|Filter sheets with material|"));
///////////////////

PropDouble dTLength(4,U(12000),T("|Total Length|"));
PropDouble dOffset(5,U(2000),T("|Offset front View / top View|"));
PropDouble dOffsetTOp(6,U(1500),T("|Offset Between Elements|"));
PropDouble dOffsetTOpV(7,U(8000),T("| Y Offset Between Elements|"));
// filter elements with external code
PropString sFilterBCd(5,"",T("|External walls beamcode|"));
String sFBCd = sFilterBCd + ";";
sFBCd .makeUpper();




String arSFBC[0];
int nIndexBC = 0; 
int sIndexBC = 0;
while(sIndexBC < sFBCd.length()-1){
  String sTokenBC = sFBCd.token(nIndexBC);
  nIndexBC++;
  if(sTokenBC.length()==0){
    sIndexBC++;
    continue;
  }
  sIndexBC = sFBCd.find(sTokenBC,0);
  sTokenBC.trimLeft();
  sTokenBC.trimRight();
  arSFBC.append(sTokenBC);
}


//-------external code ordering 
for(int i=0;i<arSFBC.length()-1;i++)
	for(int j=i+1;j< arSFBC.length(); j++)
	{
		String strA=arSFBC[i];
		String strB=arSFBC[j];
			
		if(strA>strB)
		{
			int a =2;
				
			arSFBC.swap(i,j);
		}
	}
		
//--------------------------------------------




String arHsbId[]={"88","90","214","18","114","12","130","24","81","82","131","133","79","80","30","87","89","95","99","138","76","74","96","75","73","95","32","139","140"};
char arCross[]={'/','/','/','X','X','/','/','X','X','X','X','X','/','/','X','X','X','\\','\\','X','X','/','\\','X','/','\\',' ','O','O'};



if( _bOnInsert )
{
	_Pt0 = getPoint("select Insertion Point" );

	PrEntity ssE(T("Select  element /s"),Element());
	if( ssE.go() ){
		Element elem[0];
		elem = ssE.elementSet();
		for( int i = 0; i < elem.length(); i++ )
		{
			Element el = (Element)elem[i]; // cast the entity to a element    
			_Element.append(el);
		}
	}
		showDialogOnce();
		return;
}

// declare standards
Element el[0];
Display dp(1); // use color red
dp.textHeight(1);


if (_Element.length() ==0)
{
	reportMessage("\n"+T("The Tsl needs unless One walls"));
	eraseInstance();
	return;
}
//get elements
//double aswd=_Element.length();
for(int i=0;i<_Element.length();i++)
{
	ElementWallSF sfWall=(ElementWallSF) _Element[i];
	if(sfWall.bIsValid())
	{
		el.append(sfWall); 
	//	setDependencyOnEntity(_Element[i]);
	}
}
CoordSys csAux(_Pt0,_XW,-_ZW,_YW);	
	
	
CoordSys cs[0];
Vector3d vx[0], vy[0], vz[0];
Point3d ptOrg[0];


for (int i=0; i<el.length(); i++)
{
	cs.append(el[i].coordSys());
	vx.append(el[i].coordSys().vecX());	
	vy.append(el[i].coordSys().vecY());
	vz.append(el[i].coordSys().vecZ());	
	ptOrg.append(el[i].coordSys().ptOrg());		
}

///////////////////////////////////////////////////////////points distribution front view 
Point3d ptLocation[0]; 
Point3d ptElEnd[0];
Line ln(_Pt0,_YW);

//ptLocation.append(_Pt0);
//ptLocation[0].vis(1);

//total length of presentation
Point3d ptMaxLength=_Pt0+_XW*dTLength;
PLine plOut=el[0].plOutlineWall();
double dLength=abs ( el[0].vecX().dotProduct(plOut.ptStart()-plOut.ptMid()));

if(dTLength<dLength)
{
	dTLength.set(U(12000));
	setExecutionLoops(2);
}

_XW.vis(_Pt0,1);
_YW.vis(_Pt0,3);

ptMaxLength.vis(7);
		




//collecting the external walls

//element Ext
Element elExt[0];
Element elInt[0];

for(int i=0;i<arSFBC.length();i++)
{
	for(int j=0;j<el.length();j++)
	{
		if(el[j].code()==arSFBC[i])
		{
			elExt.append(el[j]);		
		}
	}
}

//ordering the external walls by number

for(int h=0;h<arSFBC.length();h++)
{
	for(int i=0;i<elExt.length()-1;i++)
		for(int j=i+1;j< elExt.length(); j++)
		{
			if(elExt[i].code()==arSFBC[h] && elExt[j].code()==arSFBC[h])
			{
				String cod=arSFBC[h];
				
				String a=elExt[i].code();
				String b= elExt[j].code();
				
				String an=elExt[i].number();
				String bn=elExt[j].number();
			
				if(elExt[i].number()>elExt[j].number())
				{
					elExt.swap(i,j);
				}
			}
		}
}


//collecting the internal walls
elInt=el;

for(int i=0;i<arSFBC.length();i++)
{
	String a=arSFBC[i];
	for(int j=0;j<elInt.length();j++)
	{
		String b=elInt[j].code();
		if(elInt[j].code()==arSFBC[i])
		{
			
			elInt.removeAt(j);
			j--;
		}
	}
}

//ordering the internal walls by code

for(int i=0;i<elInt.length()-1;i++)
	for(int j=i+1;j< elInt.length(); j++)
	{			
		if(elInt[i].code()>elInt[j].code())
		{
			
			elInt.swap(i,j);
		}
	}
	


//ordering the internal walls by number
for(int i=0;i<elInt.length()-1;i++)
		for(int j=i+1;j< elInt.length(); j++)
		{
			if(elInt[i].code()==elInt[j].code())
			{
				
				
				String a=elInt[i].code();
				String b= elInt[j].code();
				
				String an=elInt[i].number();
				String bn=elInt[j].number();
			
				if(elInt[i].number()>elInt[j].number())
				{
					elInt.swap(i,j);
				}
			}
		}

//set el length with 0	
el.setLength(0);
for(int i=0;i<elExt.length();i++)
{
	el.append(elExt[i]);
}

//add the external walls first
for(int i=0;i<elInt.length();i++)
{
	el.append(elInt[i]);
}

//add internal walls
for(int i=0;i<el.length();i++)
{
	String a= el[i].code();
	String b=el[i].number();
}



for(int i=0;i<el.length();i++)
{
	PLine plOut=el[i].plOutlineWall();
	double dLength=abs ( el[i].vecX().dotProduct(plOut.ptStart()-plOut.ptMid()));
	Point3d ptAuxST;
	Point3d ptAuxED;
	
	int nCode=0;
	
	if(i!=0)
	{
		if(el[i].code()!=el[i-1].code())
			nCode=1;
	}
		
	
	if(i==0)
	{
		ptLocation.append(_Pt0);
		ptElEnd.append( ptLocation[i]+_XW*dLength);
		ptAuxST=_Pt0;
	
		ptAuxED=ptElEnd[0];
	}
	else
	{
		ptAuxST= ptElEnd[i-1]+_XW*dOffsetTOp;
	
		ptAuxED=ptAuxST+_XW*dLength;
	}

	if(_XW.dotProduct(ptMaxLength-ptAuxED)<0|| nCode==1)   //cambia   abajo el elemento
	{
		ptAuxST= ptLocation[i-1]-_YW*dOffsetTOpV;
		ptAuxST=ln.closestPointTo(ptAuxST);

		ptAuxED=ptAuxST+_XW*dLength;
	}
	if(i!=0)
	{
		ptLocation.append(ptAuxST);
		ptElEnd.append(ptAuxED);
	}

	
	/////////////////////////////////////////////////////////////////////////////////////////////////////////////////ROBERT
	Point3d ptOrig=el[i].ptOrg();
	CoordSys csW(ptOrig,el[i].vecX(),el[i].vecY(),el[i].vecZ());									// AGAIN
	csW.setToAlignCoordSys(  ptOrig,el[i].vecX(),el[i].vecY(),el[i].vecZ(),ptLocation[i],_XW,_YW,_ZW);

	Beam bmAll [] = el[i].beam();
	Beam arBmVer [] = el[i].vecX().filterBeamsPerpendicularSort(bmAll);
	Beam arBmHor [] = el[i].vecY().filterBeamsPerpendicularSort(bmAll);
	
	//Removing the turned beams
	for(int j = 0; j<arBmVer.length(); j++)
	{
		if(arBmVer[j].dD(el[i].vecZ()) < arBmVer[j].dD(el[i].vecX()))
		{
			arBmVer.removeAt(j);
			j--;
		}
	}

	
	///Beam Point List on X -------------------------------------
	//Type of dim collection for List
	int nType = _kLeft;
	
	if(nStartEnd == 1)
		nType = _kRight;
	if(nStartEnd == 2)
		nType = _kCenter;

	
	//DimLine
	DimLine dml (ptOrig, el[i].vecX(), el[i].vecY());
	Point3d ptDim [] = dml.collectDimPoints(arBmVer, nType);
	
	//Element Height
	Line lnElOrg (ptOrig,el[i].vecY());
	Point3d ptAllVertices [0];
	
	//Wall Volumen
	double dElVol;
	for(int g = 0; g<bmAll.length(); g++)
	{
		ptAllVertices.append(bmAll[g].realBody().extremeVertices(-el[i].vecY()));
		dElVol += bmAll[g].volume();
		
	}
	
	Point3d ptToHeight [] = lnElOrg.projectPoints(ptAllVertices);
	ptToHeight = lnElOrg.orderPoints(ptToHeight);
	
	double dElHeigth = el[i].vecY().dotProduct(ptToHeight[ptToHeight.length()-1] - ptToHeight[0]);//Element Height
	
	//Point where be displayed the list
	Point3d ptToDisp = ptOrig + el[i].vecY()*dElHeigth- el[i].vecX()*dDistList ;	
	ptToDisp .transformBy(csW);
	Point3d ptAux = ptToDisp;
		
	//Store the viewport scale
	Display disp(-1);
	disp.dimStyle(sDimLayout);
	
	//Display the dimensions at the left side
	int nCon = 1;
	int nRow =0;//control the columns
	for(int c=0; c<ptDim.length(); c++)
	{
		if(c >(nColumn*nCon)-1 )
		{
			ptToDisp = ptAux - _XW*dDistBetList *nCon;  //aqui
			nCon++;
			nRow=0;
		}//end if

		double dDist = abs(el[i].vecX().dotProduct(ptOrig - ptDim[c]));
		int nDist = dDist;
//		ptToDisp .transformBy(csW);
									                             //+_YW*dDistListY 
		disp.draw(nDist, ptToDisp - _YW*dTextY *nRow, _XW , _YW, 1,1);
		nRow++;			
	}
	
	//Beams location of last point-------------------------------------
	//Body to intersect all bottom plates
	Body bdBotInter (ptOrig,el[i].vecX(),el[i].vecY(),el[i].vecZ(), U(10000), U(25), U(25), 1, 1,-1);
	
	//all bottom plates
	Beam bmBots [] = bdBotInter.filterGenBeamsIntersect(arBmHor);
	bmBots = el[i].vecY().filterBeamsPerpendicularSort(bmBots);
	
	if(bmBots .length()==0)
	{
		el.removeAt(i);
		ptLocation.removeAt(i);
		ptElEnd.removeAt(i);
		
		i--;
		continue;	
	}
	Beam bmVer [0];

	for(int k= 0; k< bmBots.length(); k++)
	{
		for(int l = 0; l < arBmVer.length(); l++ )
		{
			if(arBmVer[l].hasTConnection(bmBots[k], U(2), TRUE))
			
				bmVer.append(arBmVer[l]);
						
		}//next j
		
	}//next i
	
	
	Beam arBmaux[0];
	//Point3d ptVerBot [0];
	Beam bmToDim [0];
	for(int s =0; s<bmVer.length()-1; s++)
	{
		if(arBmaux.length()==0)
		{
		arBmaux.append(bmVer[s]);
		}
      	
		if(abs(el[i].vecX().dotProduct(bmVer[s].ptCen() - bmVer[s+1].ptCen())) <= bmVer[s].dD(el[i].vecX())*.5 +  bmVer[s+1].dD(el[i].vecX())*.5 +U(1) && s < bmVer.length()-2)
		{
			arBmaux.append(bmVer[s+1]);
		
			if( abs(el[i].vecX().dotProduct(bmVer[s+1].ptCen() - bmVer[s+2].ptCen())) <= bmVer[s+1].dD(el[i].vecX()) + U(1,"mm") && s == bmVer.length()-3)
			arBmaux.append(bmVer[s+2]);
		
			continue;
		}
		else 
		{
			if(arBmaux.length() >=2)
				bmToDim.append(arBmaux[0]);
					
			else
				bmToDim.append(bmVer[s]);
			
			
			if(s == bmVer.length()-2)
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
		
	DimLine dlBot (el[i].ptOrg(), el[i].vecX(),el[i].vecY());
	Point3d ptVerBot [] = dlBot.collectDimPoints(bmToDim, nTypeBot);

	int nLast=0;
	for(int n = 0; n<ptVerBot.length(); n ++)
	{
		PLine plDimBmLast;//line of dimension
		Point3d ptPs = ptVerBot[n];//point to display the dimension
		ptPs.transformBy(csW);
		
		//Displaying the value
		nLast = abs(el[i].vecX().dotProduct(ptOrig - ptVerBot[n]));
		disp.draw(nLast, ptPs- _YW*U(500),  _YW, -_XW, 1,1 );
			
		//Displaying the polyline
		plDimBmLast.addVertex(ptPs- _YW*U(500));
		plDimBmLast.addVertex(ptPs- _YW*U(200));
		//plDimBmLast.transformBy(csW);
		disp.draw(plDimBmLast);

	}//next n
	
	//Show the beams code (J or C)

	String strVer [0];//array of codes

	for(int r =0; r< bmVer.length(); r++)
		strVer.append("S");
	
	int nBmType [] ={_kSFSupportingBeam, _kCrippleStud };
	String strToType [] = {"C", "C"};
	
	for(int r =0; r< bmVer.length(); r++)
	{
		int nLoc = nBmType.find(bmVer[r].type(), -1);
		if(nLoc !=-1)
			strVer[r]= strToType [nLoc];
			
	}//next r
	
	Point3d ptShowCode [0];//location point to display the codes
	
	ptShowCode  = dml.collectDimPoints(bmVer, _kCenter);//collect all display points
	for(int r = 0; r<ptShowCode.length(); r++)
	{
		Point3d ptAuxi = ptShowCode[r] - el[i].vecY()*U(80);
		ptAuxi.transformBy(csW);
		
		disp.draw(strVer[r], ptAuxi, _XW, _YW,0,0);
	}//next r
	
	//Bottom plates dimensions-------------------------------------
	
	//Points to be dimensioned
	Point3d ptIniBot [] = bmBots[0].envelopeBody().extremeVertices(el[i].vecX());
	Point3d ptFinBot [] = bmBots[bmBots.length()-1].envelopeBody().extremeVertices(-el[i].vecX());
	
	DimLine dmBot (ptIniBot [0]- el[i].vecY()*U(700) , el[i].vecX(), el[i].vecY());
	
	Dim dimBot (dmBot, ptIniBot [0], ptFinBot [0]);
	dimBot.transformBy(csW);
	
	disp.draw(dimBot);
	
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
	Sheet shAll []= el[i].sheet(), shToWork [0];
	for(int x =0; x<arSFBC.length(); x++)
	{
		for(int y =0; y<shAll.length(); y++)
		{
			if(arSFBC[x] == shAll[y].material())
			{
				shToWork.append(shAll[y]);
			}
		}

	}
	Point3d ptSheetTop = ptOrig+ el[i].vecY()*dElHeigth;//reference point
	DimLine dmSheetTop (ptSheetTop+ el[i].vecY()*U(100), el[i].vecX(),el[i].vecY());
	Line lnTopSheet (ptSheetTop+ el[i].vecY()*U(100),el[i].vecX());
	Line lnElOrgX (ptOrig, el[i].vecX());
	
	if(shToWork.length() > 0)
	{
		//Top sheets Dimension
		//Point3d ptSheetToDim [] = dmSheetTop.collectDimPoints(shAll, _kLeftAndRight);
		Point3d ptSheetToDim [] = dmSheetTop.collectDimPoints(shToWork, _kLeftAndRight);
				
		ptSheetToDim = lnTopSheet.projectPoints(ptSheetToDim);
		ptSheetToDim = lnTopSheet.orderPoints(ptSheetToDim, U(1));
		
		Dim dmSheetTop (dmSheetTop,ptSheetToDim ,"<>","<>",_kDimDelta );
		dmSheetTop.transformBy(csW);//ms2ps
		disp.draw(dmSheetTop);
		
		//Sheet Diagonal
		Plane plSheet (ptOrig, el[i].vecZ());
		//for (int i=0; i<shAll.length(); i++)
		Display dp (-1);
		dp.color(nColor);
		for (int r=0; r<shToWork.length(); r++) 
		{
			 // loop over list items
  			//Sheet sh = shAll[i];
			Sheet sh = shToWork[r];
			
			//Showing the shapes of the sheets
			Body bdSheet = sh .realBody();
			PlaneProfile plSheet = bdSheet.shadowProfile(plSheet);
			PLine plSheets [] = plSheet.allRings();
			PLine plnSheet = plSheets[0];
			PLine plEnv = plnSheet;
			
			plnSheet.transformBy(csW);//ms2ps
			dp.draw(plnSheet);
			
    			Point3d ptEnv[] = plEnv.vertexPoints(1);

  			for (int j=0;j<ptEnv.length();j++)
		    		ptEnv[j].transformBy(csW);//ms2ps
		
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
			
			///////////////////////////////////////////////////////////////////////////////

	
			PLine plDia(ptMin,ptMax);	
			String sLineStyle="DASHED";
			Display dispSheet (-1);
			dispSheet.lineType(sLineStyle);
			dispSheet.color(-1);
			if(!nYesNoSheet)
				dispSheet.draw(plDia);
		}
	}
	disp.color(-1);

	//Openings-------------------------------------

	Opening opAll [] = el[i].opening();
	Point3d ptAllVerticesX [0];
	for(int j = 0; j<bmAll.length(); j++)
		ptAllVerticesX.append(bmAll[j].realBody().extremeVertices(-el[i].vecX()));

	ptAllVerticesX = lnElOrgX.projectPoints(ptAllVerticesX);
	ptAllVerticesX = lnElOrgX.orderPoints(ptAllVerticesX);
	
	Point3d ptToDimOp [0];//Points to Dim Horizontal
	ptToDimOp.append(ptOrig);
	ptToDimOp.append(ptAllVerticesX [ptAllVerticesX.length()-1 ]);
	
	DimLine dlOp (ptOrig + el[i].vecY()*dElHeigth*.75, el[i].vecX(),el[i].vecY());
	
	if(opAll.length() > 0)
	{	
		Line lnOp (ptOrig + el[i].vecY()*dElHeigth*.75, el[i].vecX());
		for(int j = 0; j<opAll.length(); j++)
		{
			//Horizontal
			PLine plOp = opAll[j].plShape();
			Point3d ptOp [] = plOp.vertexPoints(TRUE);
						
			ptOp = lnOp.projectPoints(ptOp);
			ptOp = lnOp.orderPoints(ptOp);
			
			ptToDimOp.append(ptOp[0]);
			ptToDimOp.append(ptOp[ptOp.length()-1]);
							
		}//next j
		
		ptToDimOp = lnOp.projectPoints(ptToDimOp);
		ptToDimOp = lnOp.orderPoints(ptToDimOp);
		
		Dim dmOp (dlOp, ptToDimOp,"<>","<>",_kDimDelta );
		dmOp.transformBy(csW);//ms2ps
		disp.draw(dmOp);
		
		//Vertical
		for(int j = 0; j<opAll.length(); j++)
		{
			PLine plOp = opAll[j].plShape();
			Point3d ptOp [] = plOp.vertexPoints(TRUE);
		
			ptOp = lnElOrgX.projectPoints(ptOp);
			ptOp = lnElOrgX.orderPoints(ptOp);
			
			DimLine dlOpVer (ptOp[ptOp.length()-1] - el[i].vecX()*U(150), el[i].vecY(),-el[i].vecX());
			Line lnOpVer (ptOp[ptOp.length()-1] - el[i].vecX()*U(150), el[i].vecY());
			
			PLine plOpVer = opAll[j].plShape();
			Point3d ptOpVer [] = plOpVer.vertexPoints(TRUE);
		
			ptOpVer = lnOpVer.projectPoints(ptOpVer );
			ptOpVer = lnOpVer.orderPoints(ptOpVer );
			
			Point3d ptToDimOpVer [0];
			ptToDimOpVer.append(ptOrig);
			ptToDimOpVer.append(ptOpVer [0]);
			ptToDimOpVer.append(ptOpVer [ptOp.length()-1]);
			
			ptToDimOpVer =  lnOpVer.projectPoints(ptToDimOpVer);
			ptToDimOpVer =  lnOpVer.orderPoints(ptToDimOpVer);
			
			Dim dmOpVer (dlOpVer , ptToDimOpVer ,"<>","<>",_kDimDelta );
			dmOpVer.transformBy(csW);//ms2ps
			disp.draw(dmOpVer );
		
		}//next j
			
	}//end if
	
	//Dimension for Blokings-------------------------------------

	DimLine dlBlock ( ptFinBot [0]+ el[i].vecX()*U(200),el[i].vecY(),-el[i].vecX());
	Line lnBlocking ( ptFinBot [0]+el[i].vecX()*U(200), el[i].vecY());
	Point3d ptToDimBlock [0];
	ptToDimBlock.append(ptOrig);
	int nConf = 0;

	for(int j = 0; j<bmAll.length(); j++)
	{
		if(bmAll[j].type() == _kSFBlocking)
		{
			Body bdBlock = bmAll[j].envelopeBody();
			Point3d ptExt [] = bdBlock.extremeVertices(-el[i].vecY());
			ptToDimBlock.append(ptExt [0]);
			nConf =1;
			
		}//end if
	
	}//next i

	if(nConf==1)
	{
		ptToDimBlock = lnBlocking.projectPoints(ptToDimBlock);
		ptToDimBlock = lnBlocking.orderPoints(ptToDimBlock,U(1));

		Dim dmBlock (dlBlock, ptToDimBlock,"<>","<>",_kDimDelta );
		dmBlock.transformBy(csW);//ms2ps
		disp.draw(dmBlock);
	}//end if
	
	//Dimension for lintols
	
	DimLine dlLint ( ptFinBot [0]+ el[i].vecX()*U(300), el[i].vecY(),-el[i].vecX());
	Line lnLint (ptFinBot [0]+ el[i].vecX()*U(300),el[i].vecY());
	Point3d ptToDimLint [0];
	ptToDimLint.append(ptOrig);
	int nConfH = 0;
	
	for(int j = 0; j<bmAll.length(); j++)
	{
		if(bmAll[j].type() == _kHeader)
		{
			Body bdLint = bmAll[j].envelopeBody();
			Point3d ptExt [] = bdLint.extremeVertices(el[i].vecY());
			ptToDimLint.append(ptExt [0]);
			nConfH = 1;
											
		}//end if
				
	}//next j
	
	if(nConfH > 0)
	{
		ptToDimLint = lnLint.projectPoints(ptToDimLint );
		ptToDimLint = lnLint.orderPoints(ptToDimLint, U(1));

		Dim dmLint (dlBlock, ptToDimLint ,"<>","<>",_kDimDelta );
		dmLint.transformBy(csW);//ms2ps
		disp.draw(dmLint);
				
	}//end if
	
	//Display Lintols description-------------------------------------

	for(int j =0; j< opAll.length(); j++)
	{
		PLine plOp = opAll[j].plShape();
		Body bdOp(plOp, el[i].vecZ()*U(300), 0);
		bdOp.transformBy(el[i].vecY()*U(100));
		Beam bmInter [] = bdOp.filterGenBeamsIntersect(bmAll), bmLint[0];
		int nCount =0;
		double dBmLinW, dBmLinH, dBmLinL;
				
		for(int k=0; k<bmInter.length(); k++)
		{
			if(bmInter[k].type() == _kHeader)
			{
				bmLint.append(bmInter[k]);
				nCount ++;
				dBmLinW = bmInter[k].dD(el[i].vecZ());
				dBmLinH = bmInter[k].dD(el[i].vecY());
				dBmLinL = bmInter[k].dL();
			}
		}//next k
		
		if(nCount > 0)
		{
			Point3d ptDispLint = bmLint[0].ptCen();
	
			ptDispLint.transformBy(csW);//ms2ps
			disp.draw(nCount + "/"+ dBmLinW+ "x" + dBmLinH+ "x"  + dBmLinL, ptDispLint,  _XW,_YW, 0,0);

		}//end if
		
	}//next j
	
	//Wall Height Dimension -------------------------------------

	DimLine dlWall ( ptFinBot [0]+el[i].vecX()*U(600),el[i].vecY(),-el[i].vecX());
	Line lnWall (ptFinBot [0]+ el[i].vecX()*U(600), el[i].vecY());
	Point3d ptToDimWallH [0];
	ptToDimWallH.append(ptOrig);
	ptToDimWallH.append( ptToHeight[ptToHeight.length()-1]);
	
	ptToDimWallH = lnWall.projectPoints(ptToDimWallH);
	ptToDimWallH = lnWall.orderPoints(ptToDimWallH);
	
	Dim dmWall (dlWall, ptToDimWallH, "<>","<>",_kDimDelta );
	dmWall.transformBy(csW);//ms2ps
	disp.draw(dmWall);
	
	//Wall definition-------------------------------------

	String strWallDes = el[i].definition();
	Point3d ptDefi = ptFinBot [0] + el[i].vecY()*(abs(el[i].vecY().dotProduct((ptSheetTop+ el[i].vecY()*U(300)) - ptOrig)));
	
	int nBmW = el[i].dBeamHeight();
	int nElW = el[i].dBeamWidth();
	int nElWeight = dFactor * dElVol /1000000000;
	
	ptDefi.transformBy(csW);//ms2ps
	disp.draw(strWallDes + " " + nBmW + "x" + nElW + " (" + nElWeight + " kg)", ptDefi,  _XW,_YW, -1,0);
	
	//Nailing descrption-------------------------------------

	Point3d ptNail = ptIniBot [0] - el[i].vecY()*U(750) ;
	ptNail.transformBy(csW);//ms2ps
	
	if(shAll.length() == 0)
		disp.draw("Cladding Nailing: N/A", ptNail,  _XW,_YW, 1,0);
	else
		disp.draw("Cladding Nailing: ", ptNail,  _XW,_YW, 1,0);
		
	//Show Diagonal of Wall -------------------------------------
	
 	Plane pn(ptOrig, el[i].vecZ());

	// get PP
	 PlaneProfile pp(pn);
	 PlaneProfile ppContour(pn);
	 PlaneProfile ppAllBm[0];
   
	 for (int j = 0 ; j< bmAll.length(); j++){
	  Body bd=bmAll[j].realBody();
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
 
	 for (int j = 0 ; j < plAllContour.length(); j++)
	  if (plAllContour[j].area() > plContour.area())
	   plContour = plAllContour[j];
	 
	 ppContour = PlaneProfile(plContour);
	 ppContour.vis(3); 
  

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
		Vector3d vecYDiag = el[i].vecZ().crossProduct(vecXDiag);
		vecYDiag.normalize();
		
		if(el[i].vecY().dotProduct(vecYDiag)< 0)
			vecYDiag = - vecYDiag;
			
		if(el[i].vecX().dotProduct(vecXDiag)< 0)
			vecXDiag = - vecXDiag;
		
		DimLine dlDiagonal ( ptStart1, vecXDiag ,vecYDiag );
		Dim dimDiagonal (dlDiagonal, ptStart1, ptEnd1);
		dimDiagonal.transformBy(csW);//ms2ps
		
		if(!nYesNo)
			disp.draw(dimDiagonal);
		
	}
	
	//Angled Dimension
	Vector3d vecAngle[0];
	int nAngle=FALSE;
	Point3d ptAngled[0];
	for (int j=0; j<ptExtEle.length(); j++)
	{
		int iN = j==ptExtEle.length()-1 ? 0 : j+1;
		
		if (!((ptExtEle[j]-ptExtEle[iN]).isParallelTo(el[i].vecX()) || (ptExtEle[j]-ptExtEle[iN]).isParallelTo(el[i].vecY())))
		{
			nAngle=TRUE;
			ptAngled.append(ptExtEle[j]);
			ptAngled.append(ptExtEle[iN]);
		}
	}
	
	for(int j=0; j<ptAngled.length()-2; j+=2 )
	{
		if (ptAngled.length()>2)
		{
			Vector3d vecLin (ptAngled[j]-ptAngled[j+1]);
		  	if (abs(vecLin.dotProduct(ptAngled[j+2]-ptAngled[j+3]))>0.99)
			{
			   	ptAngled.removeAt(j+2);
 				ptAngled.removeAt(j+1);
 			 	j -= 2;
			} 
		}
	}
	
	for (int j=0; j<ptAngled.length()-1; j+=2)
	{
		Point3d ptDim[0];
		Vector3d vecDim = _XW;
		DimLine dlAngled;
		if(el[i].vecY().dotProduct(ptAngled[j] - ptOrig) < el[i].vecY().dotProduct(ptAngled[j+1] - ptOrig))
		{
			ptDim.append(ptOrig);
			ptDim.append(ptAngled[j]);
			
			if(el[i].vecX().dotProduct( ptAngled[j] - ptMit) < 0 )
			{
				vecDim = -_XW;
				DimLine dlAngledAux(ptOrig+vecDim *U(200), el[i].vecY(), -el[i].vecX());
				dlAngled = dlAngledAux;
			}
			else
			{
				ptDim = lnBlocking.projectPoints(ptDim);
				DimLine dlAngledAux(ptFinBot [0] +vecDim *U(200), el[i].vecY(), -el[i].vecX());
				dlAngled = dlAngledAux;
			}
			
		}
		
		else 
		{
			ptDim.append(ptOrig);
			ptDim.append(ptAngled[j+1]);
			if(el[i].vecX().dotProduct( ptAngled[j+1] - ptMit) < 0 )
			{
				vecDim = -_XW;
				DimLine dlAngledAux(ptOrig+vecDim *U(200), el[i].vecY(), -el[i].vecX());
				dlAngled = dlAngledAux;

			}
			else
			{
				ptDim = lnBlocking.projectPoints(ptDim);
				DimLine dlAngledAux(ptFinBot [0] +vecDim *U(200), el[i].vecY(), -el[i].vecX());
				dlAngled = dlAngledAux;

			}
			
		}//end if
		
		//DimLine dlAngled(el.ptOrg()+vecDim *U(200), vy, -vx);
		// dimline
		Dim dimAngled (dlAngled, ptDim, "<>",  "<>", _kDimDelta, _kDimNone);
		dimAngled.setDeltaOnTop(TRUE);

		dimAngled.transformBy(csW);//ms2ps
		disp.draw(dimAngled);
			
	}//next i

       /////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
}



for(int i=0; i<el.length(); i++)
{
	PLine plEn=el[i].plEnvelope();
	double dHei=abs ( el[i].vecY().dotProduct(plEn.ptStart()-plEn.ptMid()));
		
	Point3d ptOrig=el[i].ptOrg();
	
	CoordSys csW(ptOrig,el[i].vecX(),el[i].vecY(),el[i].vecZ());
	csW.setToAlignCoordSys(  ptOrig,el[i].vecX(),el[i].vecY(),el[i].vecZ(),ptLocation[i],_XW,_YW,_ZW);

	
	Beam bmEl[]=el[i].beam();
	Beam bmVert[]=el[i].vecX().filterBeamsPerpendicular(bmEl); //element vertical beams
		
	// bottom plate
	Beam bmBott[0];
	for(int j=0;j<bmEl.length();j++)
	{
		if(bmEl[j].type()==_kSFBottomPlate)
		bmBott.append(bmEl[j]);
	}
	
	//finding t conection with the bottom plates
	
	for(int b=0;b<bmVert.length();b++)
	{
		for(int d=0;d<bmBott.length();d++)
		{
			if(bmVert[b].hasTConnection(bmBott[d],U(1),FALSE)  )
			{
				bmBott.append(bmVert[b]);
			}
		}
	}

	Plane plFrontV(ptOrig, el[i].vecZ());//plane front view
	for(int b=0;b<bmEl.length();b++)
	{
		Body bdR=bmEl[b].realBody();
		
		PlaneProfile ppParc=bdR.shadowProfile(plFrontV);
		PLine pl[]=ppParc.allRings();
		pl[0].transformBy(csW);
		dp.draw(pl[0]);
	}
	
	Plane pnTopView(ptOrig, el[i].vecY());
	PLine plTopView[0];
	
	String strInt="Int";
	String strEx="Ext";
	
	for(int b=0;b<bmBott.length();b++)
	{
		csW.setToAlignCoordSys(  ptOrig,el[i].vecX(),el[i].vecY(),el[i].vecZ(),ptLocation[i]+_YW*dHei+_YW*dOffset,_XW,_ZW,_YW);
		
		// ---------------create the "X" nin the vertical beams
		 int iHsbId = arHsbId.find(bmBott[b].name("hsbId"));	
		if ( iHsbId!=26)//iHsbId>-1&&
		{
			double dHL = bmBott[b].dL()/2;
			double dHH = bmBott[b].dH()/2;
			double dHW = bmBott[b].dW()/2;

    			Point3d ptM = bmBott[b].ptCen();
   			
			Point3d pta = bmBott[b].ptCen()+bmBott[b].vecX()*dHL+bmBott[b].vecY()*dHW+bmBott[b].vecZ()*dHH;
			pta =pnTopView.closestPointTo(pta );
		

   			Point3d ptb = bmBott[b].ptCen()-bmBott[b].vecX()*dHL-bmBott[b].vecY()*dHW-bmBott[b].vecZ()*dHH;
			ptb =pnTopView.closestPointTo(ptb );

		

   			Point3d ptc = bmBott[b].ptCen()+bmBott[b].vecX()*dHL-bmBott[b].vecY()*dHW+bmBott[b].vecZ()*dHH;
			ptc =pnTopView.closestPointTo(ptc );

		 
   			Point3d ptd = bmBott[b].ptCen()-bmBott[b].vecX()*dHL+bmBott[b].vecY()*dHW-bmBott[b].vecZ()*dHH;
			ptd =pnTopView.closestPointTo(ptd );

			 

			//pta.transformBy(csVp);
			//ptb.transformBy(csVp);
			PLine L1(pta,ptb);

 			//ptc.transformBy(csVp);
			//ptd.transformBy(csVp);
			PLine L2(ptc,ptd);
			L1.transformBy(csW);
			L2.transformBy(csW);
			dp.draw(L1);
			dp.draw(L2);
		}
		//-----------------------------------------------------	
				
		Body bdR=bmBott[b].realBody();
		
		PlaneProfile ppParc=bdR.shadowProfile(pnTopView);
		PLine pl[]=ppParc.allRings();

		pl[0].transformBy(csW);
		dp.draw(pl[0]);				
	}	
	dp.textHeight(120);
	dp.draw(strInt, ptLocation[i]+_YW*dHei+_YW*(dOffset+U(400))-_XW*U(500),_XW,_YW,0,0);
	dp.draw(strEx, ptLocation[i]+_YW*dHei+_YW*(dOffset-U(200))-_XW*U(500),_XW,_YW,0,0);
	
	dp.draw(el[i].code(), ptLocation[i]+_YW*dHei+_YW*(dOffset+U(400))+_XW*U(600),_XW,_YW,0,0);
	dp.draw(el[i].number(), ptLocation[i]+_YW*dHei+_YW*(dOffset+U(400))+_XW*U(900),_XW,_YW,0,0);


	
}
	

	






#End
#BeginThumbnail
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
MEIO_`(+Y/_CU5[[3-;O["YLIM4T\1W$31.4L'!`8$''[[KS6Y12Y$_\`AV-8
MF<7=6O\`X8_Y',Z-X;U#0+>>VTZ^T^*"27S?+^Q2L%.U5."9LX^7/)/)/TK2
M^SZ__P!!+3?_``7R?_'JU**%3C%60YXNK4DYSLV^Z7^1E_9]?_Z"6F_^"^3_
M`./4?9]?_P"@EIO_`(+Y/_CU:E%/D7G]Y/UB?9?^`Q_R,O[/K_\`T$M-_P#!
M?)_\>K%_X0^\_P"$C_M[^T+'^T-^[?\`8I,8\KR]N/.QC'/KGOCBNNHJ73B]
MS2GC:U._(TKJST6J?38R_L^O_P#02TW_`,%\G_QZC[/K_P#T$M-_\%\G_P`>
MK4HJN1>?WF?UB?9?^`Q_R,O[/K__`$$M-_\`!?)_\>K,T/PD=)UVXU9[F"6>
MX67S?*@="YDD#Y.9&&!C```X/)-=/12=.+:;Z%+%UHQE"+24M'9)7^Y!1115
MG,%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`45'#/#<(7@E21`S(61@P#*Q5AQW#`@CL014E`!1110`
M445''/#*\J1RH[Q-LD56!,;;0V#Z'#*<'L0>]`$E%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!7->,[;S;#3YS-,JP:I8D1*^U'8W<`!;'+8&<`G;
M\V2"0I7I:CF@AN$"3Q)(@97"NH8!E8,IY[A@"#V(!H`X3Q1<ZO%\0/#\XTC4
M9K"UG9+<6\T`6YE>VG,F5:4<JJIM)"X_?=<KFIJ>L7>D6UQK%N^_68;K4Q=1
M2$G-M!'</"'C!&V,8M2",?Z[(.9F+^C200RO$\D2.\3;XF903&VTKD>APS#(
M[$CO4<UC:7'G^=:P2?:(A#-OC#>;&-V$;/5?G;@\?,?4T`<9JVL^+-+.N_\`
M$PT20:5I:ZC_`,@R5?-SY_R?\?!V_P"HZ\_>Z<<S7FN>(I/$C6%A<Z7!;'5!
MIR>?922NO^ABY+DB90><KC`]<FNMFL;2X\_SK6"3[1$(9M\8;S8QNPC9ZK\[
M<'CYCZFC[#:>=YWV6#S?-\[?Y8W>9L\O?G^]L^7/7;QTH`H^&[Z[U#1S-?-`
MUREU<V[M!&8T;RIY(@P4LQ&0@.,GK7-6N@6FK>-/$4E_X=T2_MA?HCW=V`\\
M>+2W(54,1!7)'\8^\>..>WA@AMT*01)&A9G*HH4%F8LQX[EB23W))K,O/"OA
MW4;I[J^T'2[JYDQOFGLXY';``&6(R>`!^%`%5=6U&XUV[T:&;3HYK=7E\\JS
M[E8?(GEA@=Z%D,GS?=:(@#SAY?)6GB;4M!\$^#;&W^RM<76D_:#,\<85(HHH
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
&444`?__9
`

#End
