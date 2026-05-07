#Version 7
#BeginDescription
v:1.0 Initial Version   Date: 26-Jun-2006 Author: Alberto Jena (aj@hsb-cad.com)
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
U(1,"mm");

PropInt nTextHeight (0, 125, T("Text Height"));
//PropString sTextStyle (1,"Arch-dim",T("Text Style"));

PropInt nColor (1,171,T("Color"));
PropString sDimStyle(0, _DimStyles, T("Text Style"));
//PropDouble dOffset (0, U(120), T("Offset of the Note"));
PropString sMessage (1, "Fix 150 DPC", T("Message to Show"));

String strList[] = { T("No"), T( "Yes")}; 
PropString strMultipleLines (2,strList,T("Multiple Lines"), 0);
int bMultipleLines = strMultipleLines == T("No");
sMessage.trimLeft();
sMessage.trimRight();

String sListOfCodes = sMessage+" ";
String arSCode[0];
int nIndexCode = 0; 
int sIndexCode = 0;
while(sIndexCode < sListOfCodes.length()-1){
  String sTokenCode = sListOfCodes.token(nIndexCode," ");
  nIndexCode++;
  if(sTokenCode.length()==0){
    sIndexCode++;
    continue;
  }
  sIndexCode = sListOfCodes.find(sTokenCode,0);

  arSCode.append(sTokenCode);
}



if( _bOnInsert ){
	_Element.append(getElement());
	_Pt0 = _Element[0].ptOrg();
	_PtG.append(getPoint(T("Select insertion point")));

	showDialogOnce();
	return;
}
//reportNotice(_PtG.length());
// declare standards
Element el = _Element[0];

if (!el.bIsValid()) 
{
	eraseInstance();
	return;
}


Vector3d vecDirection= el.vecX();
int nLocation = 0;
String str1, str2, str3;

Display dp(-1); // choose default color: -1
// the default textstyle is taken from the default dimStyle, specified in the Hsb_settings.
dp.color(nColor); // change the color to colorindex 4
dp.dimStyle(sDimStyle); // specify dim and textstyle, also change the textHeight
dp.textHeight(nTextHeight); // specify textHeight

if (bMultipleLines)
	dp.draw(sMessage, _PtG[0], el.vecX(), _ZW, 1, 1); // draw a string with default text style with lower left corner at pnt1
else
{
	for (int i=0; i<arSCode.length(); i++)
		dp.draw(arSCode[i],_PtG[0]-_ZW*(nTextHeight*(1.5*i)), el.vecX(), _ZW, 1, 1);
	//dp.draw(str2, _PtG[0]-_ZW*(nTextHeight*1.5), vecDirection, _ZW, 1, 1);
	//dp.draw(str3, _PtG[0]-_ZW*(nTextHeight*3), vecDirection, _ZW, 1, 1);
}
// assigning
assignToElementGroup(el,TRUE, 0,'E');

#End
#BeginThumbnail

#End
