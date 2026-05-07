#Version 8
#BeginDescription
Modified by: Alberto Jena (aj@hsb-cad.com)
date:(12/Aug/2009) 
version 1.4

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
#MinorVersion 4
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
PropDouble dOffset(5,U(1000),T("|Offset front View / top View|"));
PropDouble dOffsetTOp(6,U(1500),T("|Offset Between Elements|"));
PropDouble dOffsetTOpV(7,U(8000),T("| Y Offset Between Elements|"));
// filter elements with external code
PropString sFilterBCd(5,"",T("|External Walls Code|"));
String sFBCd = sFilterBCd + ";";
sFBCd.makeUpper();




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
	_Pt0 = getPoint("Select Insertion Point" );

	PrEntity ssE(T("Select  Element /s"),Element());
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
	//ElementWallSF sfWall=(ElementWallSF) _Element[i];
	Element sfWall=_Element[i];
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
PLine plOut=el[0].plEnvelope();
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
	PLine plOut=el[i].plEnvelope();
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
	
	Beam bmHorizontal[0];
	bmHorizontal=el[i].vecY().filterBeamsPerpendicularSort(bmEl);
	if (bmHorizontal.length()>0)
		bmBott.append(bmHorizontal[0]);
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
		/*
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
		*/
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






#End
