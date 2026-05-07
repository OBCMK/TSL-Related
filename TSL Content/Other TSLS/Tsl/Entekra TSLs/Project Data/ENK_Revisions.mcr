#Version 8
#BeginDescription
On initial insertion, the allows you to specify the revision letter that you want to start with. 

Once inserted, select the table and use the grips to resize the columns. Please note that you need to resize the columns from selecting the column grips right to left. 

Once inserted, select the table, right click and pick custom:
- Add allows you to add a new line to the table. 
- Delete allows you to delete the line whose revision letter is selected in the pull down.
- Edit allows you to change the line whose revision letter is selected in the pull down.
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 9
#KeyWords 
#BeginContents
/// <history>
// #Versions
//1.5 17/05/2021 Add version Author: Robert Pol
//1.9 14.03.2023 Change to description field: Modified by: Mick Kelly
/// </history>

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

String sPath= _kPathHsbCompany+"\\Abbund\\ENKUserENG.xml";
String sFind=findFile(sPath);

if (sFind=="")
{
	reportNotice("\n ENK Users does not exist.");
	eraseInstance();
	return;
}

Map mp1;
mp1.readFromXmlFile(sPath);

String sUser[0];

if (mp1.hasMap("Name[]"))
{
	Map mpUsers=mp1.getMap("Name[]");
	for(int i=0; i<mpUsers.length(); i++)
	{
		Map mpUser=mpUsers.getMap(i);
		if (mpUser.getString("Name")!="User List")
			sUser.append(mpUser.getString("Name"));
	}
}

if (sUser.length()==0)
{
	reportNotice("\n Enk Users does not exist.");
	eraseInstance();
	return;
}

String revisionNumbers[0];
String revisionDates[0];
String revisionDestriptions[0];
String revisionDesigners[0];
String revisionCheckers[0];
Map projectMapX = subMapXProject("Revision[]");
for (int index=0;index<projectMapX.length();index++) 
{ 
	Map revisionMap = projectMapX.getMap(index); 
	if (projectMapX.keyAt(index) != "REVISION") continue;
	revisionNumbers.append(revisionMap.getString("Number"));
	revisionDates.append(revisionMap.getString("Date"));
	revisionDestriptions.append(revisionMap.getString("Description"));
	revisionDesigners.append(revisionMap.getString("Designer"));
	revisionCheckers.append(revisionMap.getString("Checker"));
}

PropString revisionNumber(0,"0",T("Revision No"));
String date = String().formatTime("%d %B %Y");
PropString revisionDate(1,date,T("Date"));
PropString revisionDescription(2,"",T("Description of Changes & Design DWG/REV/Date"));
PropString revisionDesigner(3,sUser,T("Issued by"));
PropString revisionChecker(4,sUser,T("Checked by"));

PropDouble textHeight(0,U(254),T("Text Height"));

Display dp(-1);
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
	revisionDate.set(date);
	showDialog();
	return;
}

addRecalcTrigger(_kContext, T("|Delete|"));
if (_kExecuteKey == T("|Delete|"))
{
	revisionNumber = PropString(0,revisionNumbers,T("Number"));
	revisionDate.setReadOnly(true);
	revisionDescription.setReadOnly(true);
	revisionDesigner.setReadOnly(true);
	revisionChecker.setReadOnly(true);
	showDialog();
	int indexToRemove = revisionNumbers.find(revisionNumber);
	projectMapX.removeAt(indexToRemove, true);
	revisionNumbers.removeAt(indexToRemove);
	revisionDates.removeAt(indexToRemove);
	revisionDestriptions.removeAt(indexToRemove);
	revisionDesigners.removeAt(indexToRemove);
	revisionCheckers.removeAt(indexToRemove);
	
	if (projectMapX.length() < 1)
	{
		removeSubMapXProject("Revision[]");
	}
	else 
	{
		setSubMapXProject("Revision[]", projectMapX);	
	}
}

addRecalcTrigger(_kContext, T("|Edit|"));
if (_kExecuteKey == T("|Edit|"))
{
	revisionNumber = PropString(0,revisionNumbers,T("Number"));
	showDialog();
	int indexToEdit = revisionNumbers.find(revisionNumber);
	Map revisionMap;
	revisionMap.setString("Number", revisionNumber);
	revisionMap.setString("Date", revisionDate);
	revisionMap.setString("Description of Changes & Design DWG/REV/Date", revisionDescription);
	revisionMap.setString("Designer", revisionDesigner);
	revisionMap.setString("Checker", revisionChecker);
	projectMapX.appendMap("Revision", revisionMap);
	projectMapX.swapLastWith(indexToEdit);
	projectMapX.removeAt(projectMapX.length() - 1, true);
	revisionNumbers[indexToEdit] = revisionNumber;
	revisionDates[indexToEdit] = revisionDate;
	revisionDestriptions[indexToEdit] = revisionDescription;
	revisionDesigners[indexToEdit] = revisionDesigner;
	revisionCheckers[indexToEdit] = revisionChecker;
	
	if (projectMapX.length() < 1)
	{
		removeSubMapXProject("Revision[]");
	}
	else 
	{
		setSubMapXProject("Revision[]", projectMapX);	
	}
}

addRecalcTrigger(_kContext, T("|Add|"));
if (_kExecuteKey == T("|Add|") || _bOnDbCreated)
{
	if ((_kExecuteKey == T("|Add|")))
	{
		revisionDate.set(date);
		showDialog();		
	}
	Map revisionMap;
	revisionMap.setString("Number", revisionNumber);
	revisionMap.setString("Date", revisionDate);
	revisionMap.setString("Description of Changes & Design DWG/REV/Date", revisionDescription);
	revisionMap.setString("Designer", revisionDesigner);
	revisionMap.setString("Checker", revisionChecker);
	
	revisionNumbers.append(revisionNumber);
	revisionDates.append(revisionDate);
	revisionDestriptions.append(revisionDescription);
	revisionDesigners.append(revisionDesigner);
	revisionCheckers.append(revisionChecker);
	
	projectMapX.appendMap("Revision", revisionMap);
	setSubMapXProject("Revision[]", projectMapX);	
	
}

revisionNumbers.insertAt(0, T("|Number|"));
revisionDates.insertAt(0, T("|Date|"));
revisionDestriptions.insertAt(0, T("|Description of Changes & Design DWG/REV/Date|"));
revisionDesigners.insertAt(0, T("|Designer|"));
revisionCheckers.insertAt(0, T("|Checker|"));

for (int index=0;index<revisionDestriptions.length();index++) 
{ 
	String number = revisionNumbers[index];
	String date = revisionDates[index];
	String description = revisionDestriptions[index]; 
	String designer = revisionDesigners[index];
	String checker = revisionCheckers[index];
	
	dp.draw(number,_Pt0 + _XW * tableWidth - _YW * (index * tableHeight * 2 + tableHeight),_XW,_YW,1,0);
	PLine zeroRowRectangle;
	zeroRowRectangle.createRectangle(LineSeg(_Pt0 - _YW * index * tableHeight * 2, _PtG[0] - _YW * tableHeight * 2 - _YW * index * tableHeight * 2), _XW, _YW);	
	dp.draw(zeroRowRectangle);
	
	dp.draw(date,_PtG[0] + _XW * tableWidth - _YW * (index * tableHeight * 2 + tableHeight),_XW,_YW,1,0);
	PLine firstRowRectangle;
	firstRowRectangle.createRectangle(LineSeg(_PtG[0] - _YW * index * tableHeight * 2, _PtG[1] - _YW * tableHeight * 2 - _YW * index * tableHeight * 2), _XW, _YW);	
	dp.draw(firstRowRectangle);
	
	dp.draw(description,_PtG[1] + _XW * tableWidth - _YW * (index * tableHeight * 2 + tableHeight),_XW,_YW,1,0);
	PLine secondRowRectangle;
	secondRowRectangle.createRectangle(LineSeg(_PtG[1] - _YW * index * tableHeight * 2, _PtG[2] - _YW * tableHeight * 2 - _YW * index * tableHeight * 2), _XW, _YW);
	dp.draw(secondRowRectangle);
	
	dp.draw(designer,_PtG[2] + _XW * tableWidth - _YW * (index * tableHeight * 2 + tableHeight),_XW,_YW,1,0); 
	PLine thirdRowRectangle;
	thirdRowRectangle.createRectangle(LineSeg(_PtG[2] - _YW * index * tableHeight * 2, _PtG[3] - _YW * tableHeight * 2 - _YW * index * tableHeight * 2), _XW, _YW);
	dp.draw(thirdRowRectangle);
	
	dp.draw(checker,_PtG[3] + _XW * tableWidth - _YW * (index * tableHeight * 2 + tableHeight),_XW,_YW,1,0); 
	PLine fourthRowRectangle;
	fourthRowRectangle.createRectangle(LineSeg(_PtG[3] - _YW * index * tableHeight * 2, _PtG[4] - _YW * tableHeight * 2 - _YW * index * tableHeight * 2), _XW, _YW);
	dp.draw(fourthRowRectangle);
}

PLine header;
header.createRectangle(LineSeg(_Pt0, _PtG[4] + _YW * 5 * tableHeight), _XW, _YW);

dp.draw(header);
dp.textHeight(textHeight*3);
dp.color(1);
dp.draw(T("|Revision Table|"), (_Pt0 + _PtG[4])/ 2 + _YW * 2.5 * tableHeight, _XW, _YW, 0,0);

// add legacy data for output
if (revisionDestriptions.length() > 0)
{
	setProjectRevision(revisionNumbers[revisionNumbers.length() - 1]);
	setProjectUser(revisionDesigners[revisionDesigners.length() -1]);
	MapObject moPD("MoProjectData", "MoProjectData");
	Map mp;
	if (! moPD.bIsValid())
	{
		moPD.dbCreate(mp);
	}
	
	//Create a mapObject
	mp = moPD.map();
	Map mpProjectXData = mp.getMap("mpProjectXData");
	mpProjectXData.setMapName("mpProjectXData");
	mpProjectXData.setString("stLatestRevisionDescription", revisionDestriptions[revisionDestriptions.length() - 1]);
	mpProjectXData.setString("stLatestRevisionDate", revisionDates[revisionDestriptions.length() - 1]);
	mpProjectXData.setString("iLatestRevision", revisionNumbers[revisionDestriptions.length() - 1]);
	mpProjectXData.setString("iLatestRevisionDesigner", revisionDesigners[revisionDestriptions.length() - 1]);
	mpProjectXData.setString("iLatestRevisionChecker", revisionCheckers[revisionDestriptions.length() - 1]);
	
	Map mpRevList = mp.getMap("mpProjectRevisions");
	mpRevList.setMapName("mpProjectRevisions");
	mpRevList.setString("stLatestRevisionDescription", revisionDestriptions[revisionDestriptions.length() - 1]);
	mpRevList.setString("stLatestRevisionDate", revisionDates[revisionDestriptions.length() - 1]);
	mpRevList.setString("iLatestRevision", revisionNumbers[revisionDestriptions.length() - 1]);
	mpRevList.setString("iLatestRevisionDesigner", revisionDesigners[revisionDestriptions.length() - 1]);
	mpRevList.setString("iLatestRevisionChecker", revisionCheckers[revisionDestriptions.length() - 1]);
	
	for (int i = 1; i < revisionNumbers.length(); i++)
	{
		mpRevList.setString("mpRev" + String(i + 1) + "\\Date", revisionDates[i]);
		mpRevList.setString("mpRev" + String(i + 1) + "\\Description of Changes & Design DWG/REV/Date", revisionDestriptions[i]);
		mpRevList.setString("mpRev" + String(i + 1) + "\\Issued by", revisionDesigners[i]);
		mpRevList.setString("mpRev" + String(i + 1) + "\\Checked by", revisionCheckers[i]);
	}
	
	
	mp.setMap("mpProjectXData", mpProjectXData);
	mp.setMap("mpProjectRevisions", mpRevList);
	
	moPD.setMap(mp);
	setSubMapXProject("mpProjectXData", mp);
}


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
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Add version" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="5" />
      <str nm="DATE" vl="5/17/2021 4:31:44 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Also on insert allow override of date" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="4" />
      <str nm="DATE" vl="5/17/2021 4:24:06 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Set project user with latest designer" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="3" />
      <str nm="DATE" vl="2/22/2021 11:34:48 AM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End