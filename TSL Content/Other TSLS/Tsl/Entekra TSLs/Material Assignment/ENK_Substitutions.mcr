#Version 8
#BeginDescription
#Versions
Version1.1 12-7-2021 Add sheet entities to the table. And an option to show only sheets, only beams or both. , Author Ronald van Wijngaarden

This tsl will draw a list of beams that have Substituted as sublabel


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
/// <History>//region
/// <version value="1.0" date="Date" > initial </version>
/// </History>


U(1,"mm");	
double dEps =U(.1);
int nDoubleIndex, nStringIndex, nIntIndex;
String sDoubleClick= "TslDoubleClick";
int bDebug=_bOnDebug;
bDebug = (projectSpecial().makeUpper().find("DEBUGTSL",0)>-1?true:(projectSpecial().makeUpper().find(scriptName().makeUpper(),0)>-1?true:bDebug));	
String sDefault =T("|_Default|");
String sLastInserted =T("|_LastInserted|");	
String category = T("|General|");
String sNoYes[] = { T("|No|"), T("|Yes|")};
String sEntityType[] = { T("|Beams|"), T("|Sheets|"), T("|Beams and Sheets|")};


PropDouble textHeight(0,U(0),T("Text Height"));
PropString EntityType(1, sEntityType, T("|Entity types to show|"));

Display dp(-1);
Display dp2(9);
dp.dimStyle("Entekra Design");

double tableWidth=dp.textLengthForStyle("TT","Entekra Design");
double tableHeight=dp.textHeightForStyle("TT","Entekra Design");

double ratio = tableHeight/tableWidth;
if(textHeight>0)
{
	dp.textHeight(textHeight);
	tableHeight = textHeight;
	tableWidth=tableHeight*ratio;
}

// bOnInsert
if (_bOnInsert){
	if(insertCycleCount()>1)eraseInstance();
	_Pt0=getPoint("\nSelect the upper left corner ot the table");
	_PtG.append(_Pt0 + _XW * tableWidth * 25);
	_PtG.append(_Pt0 + _XW * tableWidth * 25 * 2);
	_PtG.append(_Pt0 + _XW * tableWidth * 25 * 3);
	_PtG.append(_Pt0 + _XW * tableWidth * 25 * 4);
	_PtG.append(_Pt0 + _XW * tableWidth * 25 * 5);
	_PtG.append(_Pt0 + _XW * tableWidth * 25 * 6);
	_PtG.append(_Pt0 + _XW * tableWidth * 25 * 7);
	_PtG.append(_Pt0 + _XW * tableWidth * 25 * 8);
	_PtG.append(_Pt0 + _XW * tableWidth * 25 * 9);
	showDialog();
}
Map genbeamMap;

if (EntityType == "Beams" || EntityType == "Beams and Sheets")
{
	Entity allBeams[] = Group().collectEntities(true, Beam(), _kModelSpace);
	for (int index = 0; index < allBeams.length(); index++)
	{
		Beam beam = (Beam)allBeams[index];
		if ( ! beam.bIsValid() || beam.subLabel() != T("|Substituted|")) continue;
		String posnum = beam.posnum();
		if (genbeamMap.hasMap(posnum))
		{
			Map posnumMap = genbeamMap.getMap(posnum);
			posnumMap.appendEntity("genBeam", beam);
			genbeamMap.setMap(posnum, posnumMap);
		}
		else
		{
			Map posnumMap;
			posnumMap.appendEntity("genBeam", beam);
			genbeamMap.setMap(posnum, posnumMap);
		}
	}
}
if (EntityType == "Sheets" || EntityType == "Beams and Sheets")
{
	Entity allSheets[] = Group().collectEntities(true, Sheet(), _kModelSpace);
	for (int index = 0; index < allSheets.length(); index++)
	{
		Sheet sheet = (Sheet)allSheets[index];
		if ( ! sheet.bIsValid() || sheet.subLabel() != T("|Substituted|")) continue;
		String posnum = sheet.posnum();
		if (genbeamMap.hasMap(posnum))
		{
			Map posnumMap = genbeamMap.getMap(posnum);
			posnumMap.appendEntity("genBeam", sheet);
			genbeamMap.setMap(posnum, posnumMap);
		}
		else
		{
			Map posnumMap;
			posnumMap.appendEntity("genBeam", sheet);
			genbeamMap.setMap(posnum, posnumMap);
		}
	}
}


dp.draw(T("|Element Number|"),_Pt0 + _XW * tableWidth - _YW * (0 * tableHeight * 2 + tableHeight),_XW,_YW,1,0);
PLine zeroRowRectangle;
zeroRowRectangle.createRectangle(LineSeg(_Pt0 - _YW * 0 * tableHeight * 2, _PtG[0] - _YW * tableHeight * 2 - _YW * 0 * tableHeight * 2), _XW, _YW);	
dp2.draw(zeroRowRectangle);

dp.draw(T("|Posnum|"),_PtG[0] + _XW * tableWidth - _YW * (0 * tableHeight * 2 + tableHeight),_XW,_YW,1,0);
PLine firstRowRectangle;
firstRowRectangle.createRectangle(LineSeg(_PtG[0] - _YW * 0 * tableHeight * 2, _PtG[1] - _YW * tableHeight * 2 - _YW * 0 * tableHeight * 2), _XW, _YW);	
dp2.draw(firstRowRectangle);

dp.draw(T("|Name|"),_PtG[1] + _XW * tableWidth - _YW * (0 * tableHeight * 2 + tableHeight),_XW,_YW,1,0);
PLine secondRowRectangle;
secondRowRectangle.createRectangle(LineSeg(_PtG[1] - _YW * 0 * tableHeight * 2, _PtG[2] - _YW * tableHeight * 2 - _YW * 0 * tableHeight * 2), _XW, _YW);
dp2.draw(secondRowRectangle);

dp.draw(T("|Name|"),_PtG[2] + _XW * tableWidth - _YW * (0 * tableHeight * 2 + tableHeight),_XW,_YW,1,0); 
PLine thirdRowRectangle;
thirdRowRectangle.createRectangle(LineSeg(_PtG[2] - _YW * 0 * tableHeight * 2, _PtG[3] - _YW * tableHeight * 2 - _YW * 0 * tableHeight * 2), _XW, _YW);
dp2.draw(thirdRowRectangle);

dp.draw(T("|Grade|"),_PtG[3] + _XW * tableWidth - _YW * (0 * tableHeight * 2 + tableHeight),_XW,_YW,1,0); 
PLine fourthRowRectangle;
fourthRowRectangle.createRectangle(LineSeg(_PtG[3] - _YW * 0 * tableHeight * 2, _PtG[4] - _YW * tableHeight * 2 - _YW * 0 * tableHeight * 2), _XW, _YW);
dp2.draw(fourthRowRectangle);

dp.draw(T("|Width|"),_PtG[4] + _XW * tableWidth - _YW * (0 * tableHeight * 2 + tableHeight),_XW,_YW,1,0); 
PLine fifthRowRectangle;
fifthRowRectangle.createRectangle(LineSeg(_PtG[4] - _YW * 0 * tableHeight * 2, _PtG[5] - _YW * tableHeight * 2 - _YW * 0 * tableHeight * 2), _XW, _YW);
dp2.draw(fifthRowRectangle);

dp.draw(T("|Height|"),_PtG[5] + _XW * tableWidth - _YW * (0 * tableHeight * 2 + tableHeight),_XW,_YW,1,0); 
PLine sixthRowRectangle;
sixthRowRectangle.createRectangle(LineSeg(_PtG[5] - _YW * 0 * tableHeight * 2, _PtG[6] - _YW * tableHeight * 2 - _YW * 0 * tableHeight * 2), _XW, _YW);
dp2.draw(sixthRowRectangle);

dp.draw(T("|Length|"),_PtG[6] + _XW * tableWidth - _YW * (0 * tableHeight * 2 + tableHeight),_XW,_YW,1,0); 
PLine seventhRowRectangle;
seventhRowRectangle.createRectangle(LineSeg(_PtG[6] - _YW * 0 * tableHeight * 2, _PtG[7] - _YW * tableHeight * 2 - _YW * 0 * tableHeight * 2), _XW, _YW);
dp2.draw(seventhRowRectangle);

dp.draw(T("|Quantity|"),_PtG[7] + _XW * tableWidth - _YW * (0 * tableHeight * 2 + tableHeight),_XW,_YW,1,0); 
PLine eigthRowRectangle;
eigthRowRectangle.createRectangle(LineSeg(_PtG[7] - _YW * 0 * tableHeight * 2, _PtG[8] - _YW * tableHeight * 2 - _YW * 0 * tableHeight * 2), _XW, _YW);
dp2.draw(eigthRowRectangle);

for (int index=0;index<genbeamMap.length();index++) 
{ 
	Map posnumMap = genbeamMap.getMap(index);
	Entity genBeamEntity = posnumMap.getEntity("genBeam");
	GenBeam genBeam = (GenBeam)genBeamEntity;
	
	if ( ! genBeam.bIsValid()) continue;
	
	dp.draw(genBeam.element().number(),_Pt0 + _XW * tableWidth - _YW * ((index + 1) * tableHeight * 2 + tableHeight),_XW,_YW,1,0);
	PLine zeroRowRectangle;
	zeroRowRectangle.createRectangle(LineSeg(_Pt0 - _YW * (index + 1) * tableHeight * 2, _PtG[0] - _YW * tableHeight * 2 - _YW * (index + 1) * tableHeight * 2), _XW, _YW);	
	dp2.draw(zeroRowRectangle);
	
	dp.draw(genBeam.posnum(),_PtG[0] + _XW * tableWidth - _YW * ((index + 1) * tableHeight * 2 + tableHeight),_XW,_YW,1,0);
	PLine firstRowRectangle;
	firstRowRectangle.createRectangle(LineSeg(_PtG[0] - _YW * (index + 1) * tableHeight * 2, _PtG[1] - _YW * tableHeight * 2 - _YW * (index + 1) * tableHeight * 2), _XW, _YW);	
	dp2.draw(firstRowRectangle);
	
	dp.draw(genBeam.name(),_PtG[1] + _XW * tableWidth - _YW * ((index + 1) * tableHeight * 2 + tableHeight),_XW,_YW,1,0);
	PLine secondRowRectangle;
	secondRowRectangle.createRectangle(LineSeg(_PtG[1] - _YW * (index + 1) * tableHeight * 2, _PtG[2] - _YW * tableHeight * 2 - _YW * (index + 1) * tableHeight * 2), _XW, _YW);
	dp2.draw(secondRowRectangle);
	
	dp.draw(genBeam.material(),_PtG[2] + _XW * tableWidth - _YW * ((index + 1) * tableHeight * 2 + tableHeight),_XW,_YW,1,0); 
	PLine thirdRowRectangle;
	thirdRowRectangle.createRectangle(LineSeg(_PtG[2] - _YW * (index + 1) * tableHeight * 2, _PtG[3] - _YW * tableHeight * 2 - _YW * (index + 1) * tableHeight * 2), _XW, _YW);
	dp2.draw(thirdRowRectangle);
	
	dp.draw(genBeam.grade(),_PtG[3] + _XW * tableWidth - _YW * ((index + 1) * tableHeight * 2 + tableHeight),_XW,_YW,1,0); 
	PLine fourthRowRectangle;
	fourthRowRectangle.createRectangle(LineSeg(_PtG[3] - _YW * (index + 1) * tableHeight * 2, _PtG[4] - _YW * tableHeight * 2 - _YW * (index + 1) * tableHeight * 2), _XW, _YW);
	dp2.draw(fourthRowRectangle);
	
	dp.draw(String().formatUnit(genBeam.solidWidth(), _kLength),_PtG[4] + _XW * tableWidth - _YW * ((index + 1) * tableHeight * 2 + tableHeight),_XW,_YW,1,0); 
	PLine fifthRowRectangle;
	fifthRowRectangle.createRectangle(LineSeg(_PtG[4] - _YW * (index + 1) * tableHeight * 2, _PtG[5] - _YW * tableHeight * 2 - _YW * (index + 1) * tableHeight * 2), _XW, _YW);
	dp2.draw(fifthRowRectangle);
	
	dp.draw(String().formatUnit(genBeam.solidHeight(), _kLength),_PtG[5] + _XW * tableWidth - _YW * ((index + 1) * tableHeight * 2 + tableHeight),_XW,_YW,1,0); 
	PLine sixthRowRectangle;
	sixthRowRectangle.createRectangle(LineSeg(_PtG[5] - _YW * (index + 1) * tableHeight * 2, _PtG[6] - _YW * tableHeight * 2 - _YW * (index + 1) * tableHeight * 2), _XW, _YW);
	dp2.draw(sixthRowRectangle);
	
	dp.draw(String().formatUnit(genBeam.solidLength(), _kLength),_PtG[6] + _XW * tableWidth - _YW * ((index + 1) * tableHeight * 2 + tableHeight),_XW,_YW,1,0); 
	PLine seventhRowRectangle;
	seventhRowRectangle.createRectangle(LineSeg(_PtG[6] - _YW * (index + 1) * tableHeight * 2, _PtG[7] - _YW * tableHeight * 2 - _YW * (index + 1) * tableHeight * 2), _XW, _YW);
	dp2.draw(seventhRowRectangle);
	
	dp.draw(posnumMap.length(),_PtG[7] + _XW * tableWidth - _YW * ((index + 1) * tableHeight * 2 + tableHeight),_XW,_YW,1,0); 
	PLine eigthRowRectangle;
	eigthRowRectangle.createRectangle(LineSeg(_PtG[7] - _YW * (index + 1) * tableHeight * 2, _PtG[8] - _YW * tableHeight * 2 - _YW * (index + 1) * tableHeight * 2), _XW, _YW);
	dp2.draw(eigthRowRectangle);
}

PLine header;
header.createRectangle(LineSeg(_Pt0, _PtG[8] + _YW * 5 * tableHeight), _XW, _YW);

dp2.draw(header);
dp.textHeight(textHeight*3);
dp.color(1);
dp.draw(T("|Substitutions|"), (_Pt0 + _PtG[8])/ 2 + _YW * 2.5 * tableHeight, _XW, _YW, 0,0);


#End
#BeginThumbnail


#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HostSettings">
      <dbl nm="PreviewTextHeight" ut="L" vl="0.03937008" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BreakPoints" />
    </lst>
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="Version">
      <str nm="Comment" vl="Add sheet entities to the table. And an option to show only sheets, only beams or both." />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="1" />
      <str nm="Date" vl="7/12/2021 4:42:04 PM" />
    </lst>
    <lst nm="Version">
      <str nm="Comment" vl="First version" />
      <int nm="MajorVersion" vl="1" />
      <int nm="MinorVersion" vl="0" />
      <str nm="Date" vl="5/31/2021 2:34:13 PM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End