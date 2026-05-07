#Version 7
#BeginDescription
v:1.21 Change to Master.   Date: 23-Jun-2006 Author: Alberto Jena (aj@hsb-cad.com)
v:1.2 Bug fix.   Date: 22-Jun-2006 Author: Alberto Jena (aj@hsb-cad.com)
v:1.1 Add grip points to each text.   Date: 21-Jun-2006 Author: Alberto Jena (aj@hsb-cad.com)
v:1.0 Initial Version   Date: 15-Jun-2006 Author: Alberto Jena (aj@hsb-cad.com)



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 21
#KeyWords 
#BeginContents
// basics and props
U(1,"mm");
/*
String sBmCode=arBmH0[i].name("beamcode").token;
sBmCode.makeUpper();
//reportotice("\n" +sBmCode);
					
				if(sBmCode=="H")

*/


PropString sCode(0,"j;k;e",T("Non load bearing"));
String sListOfCodes = sCode+";";
	sListOfCodes.makeUpper();
String arSCode[0];
int nIndexCode = 0; 
int sIndexCode = 0;
while(sIndexCode < sListOfCodes.length()-1){
  String sTokenCode = sListOfCodes.token(nIndexCode);
  sTokenCode.makeUpper();
  nIndexCode++;
  if(sTokenCode.length()==0){
    sIndexCode++;
    continue;
  }
  sIndexCode = sListOfCodes.find(sTokenCode,0);

  arSCode.append(sTokenCode);
}

String arSExt[] = {"A", "B", "R", "S"};
String arSInt[] = {"C", "D", "E", "F", "G", "H", "J", "K", "P", "Q"};

PropInt nTextHeight (0, 125, T("Text Height"));
//PropString sTextStyle (1,"Arch-dim",T("Text Style"));

PropInt nColor (1,171,T("Color"));
PropString sDimStyle(1, _DimStyles, T("Text Style"));
PropDouble dOffset (0, U(120), T("Offset of the Note"));
PropString sMessage (2, "Fix 150 DPC", T("Message to Show"));


String strMsg1="Fix";
String strMsg2="150";
String strMsg3="DPC";



//_bOnInsert
if( _bOnInsert ){
	showDialogOnce();
	PrEntity ssE(T("Select a set of elements"),Element());
	if( ssE.go() ){
		Element elem[0];
		elem = ssE.elementSet();
		for( int i = 0; i < elem.length(); i++ )
		{
			Element el = (ElementWall)elem[i]; // cast the entity to a element
			_Element.append(el);
		}
	}
	return;
}//end be on insert

//check number of elements
//reportNotice("\n"+_Element.length());
if(_Element.length()==0)
{
	reportMessage("\n"+T("No element found"));
	eraseInstance(); 
	return;
}

Element elInt[0];
Element elExt[0];
Element elNLB[0];

int nLocation[0];// 0 = Side  ---  1 = Bottom

//reportNotice (_Element.length());

//Locate the specific elements in each array
for (int i=0; i<_Element.length(); i++)
{
	Element el = _Element[i];
	String aux=el.code();
	if (!el.bIsValid())
		continue;
	if (arSCode.find(el.code())>=0)
	{
		ElementWallSF elWall = (ElementWallSF) el;
		if (elWall.bIsValid())
			if (elWall.forceLevelDetail()==0)
				elNLB.append(el);
	}
	
	if (arSInt.find(el.code())>=0)
		elInt.append(el);
	
	if (arSExt.find(el.code())>=0)
		elExt.append(el);
}

Point3d ptIntersect[0];
Vector3d vecDirection[0];
Element elValids[0];

if (elExt.length()>0 || elInt.length()>0)
{
	for (int i=0; i<elExt.length(); i++)
	{
	// 	outline first wall
		PLine pl0=elExt[i].plOutlineWall();
	// vertexof outline of first wall
		//Point3d pt0[]=pl0.vertexPoints(TRUE);
	// outline second wall
		for (int j=0; j<elInt.length(); j++)
		{
			PLine pl1=elInt[j].plOutlineWall();
			Point3d pt0[]=pl1.vertexPoints(TRUE);
	
			// check points of el 0 on pline of el 1
			for(int k=0; k<pt0.length();k++)
			{
				if (pl0.isOn(pt0[k]))
				{
					nLocation.append(0);
					ptIntersect.append(pt0[k]);
					vecDirection.append(elExt[i].vecZ());
					elValids.append(elInt[j]);
					break;
				}	
			}
		}
		///////////
		for (int j=0; j<elNLB.length(); j++)
		{
			PLine pl1=elNLB[j].plOutlineWall();
			Point3d pt0[]=pl1.vertexPoints(TRUE);
	
			// check points of el 0 on pline of el 1
			for(int k=0; k<pt0.length();k++)
			{
				if (pl0.isOn(pt0[k]))
				{
					nLocation.append(1);
					ptIntersect.append(elNLB[j].ptOrg());
					vecDirection.append(elNLB[j].vecX());
					elValids.append(elNLB[j]);
					break;
				}	
			}
		}
		//////////
	}
}

double dSize1 = Unit(1500, "mm");
double dSize2 = Unit(250, "mm");

Display dp(-1); // choose default color: -1
// the default textstyle is taken from the default dimStyle, specified in the Hsb_settings.
dp.color(nColor); // change the color to colorindex 4
dp.dimStyle(sDimStyle); // specify dim and textstyle, also change the textHeight
dp.textHeight(nTextHeight); // specify textHeight

if (ptIntersect.length()>0 && _PtG.length()==0)
{
	for (int i=0; i<ptIntersect.length(); i++)
		if (nLocation[i]==0)
		{
			_PtG.append(ptIntersect[i]+(vecDirection[i]*dOffset)-_ZW*(nTextHeight*1.5-dSize1));
		}
		else
		{
			_PtG.append(ptIntersect[i]+(vecDirection[i]*dOffset)-_ZW*dSize2);
		}
}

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
//lstPropDouble.append(dOffset);

for (int i=0; i<_PtG.length(); i++)
{
	if (nLocation[i]==0)
	{
		/*_Map=Map();
		_Map.setInt("Location", nLocation[i]);
		_Map.setVector3d("Direction", vecDirection[i]);
		assignToElementGroup(elValids[i], FALSE, 0, 'Z');*/
		lstEnts.setLength(0);
		lstEnts.append(elValids[i]);
		lstPoints.setLength(0);
		lstPoints.append(elValids[i].ptOrg());
		lstPoints.append(_PtG[i]);
		lstPropString.setLength(0);
		lstPropString.append (sDimStyle);
		lstPropString.append (sMessage);
		lstPropString.append("Yes");
		tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString); 

		//dp.draw(str1, _PtG[i], vecDirection[i], _ZW, 1, 1); // draw a string with default text style with lower left corner at pnt1
		//dp.draw(str2, _PtG[i]-_ZW*(nTextHeight*1.5), vecDirection[i], _ZW, 1, 1);
		//dp.draw(str3, _PtG[i]-_ZW*(nTextHeight*3), vecDirection[i], _ZW, 1, 1);
	}
	else
	{
		/*_Map=Map();
		_Map.setInt("Location", nLocation[i]);
		_Map.setVector3d("Direction", vecDirection[i]);
		_Map.setString("Str1", strMsg1);
		_Map.setString("Str2", strMsg2);
		_Map.setString("Str3", strMsg3);
		assignToElementGroup(elValids[i], FALSE, 0, 'Z');*/
		lstEnts.setLength(0);
		lstEnts.append(elValids[i]);
		lstPoints.setLength(0);
		lstPoints.append(elValids[i].ptOrg());
		lstPoints.append(_PtG[i]);
		lstPropString.setLength(0);
		lstPropString.append (sDimStyle);
		lstPropString.append (sMessage);
		lstPropString.append("No");
		tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString); 

		//dp.draw(str4, _PtG[i], vecDirection[i], _ZW, 1, 1);
	}
	
}

eraseInstance();

#End
#BeginThumbnail




#End
