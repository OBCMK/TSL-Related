#Version 8
#BeginDescription

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
// #Versions
// 1.0 31-1-2023 Add option to select multiwall run from ENK-MultiwallManager - Author: Anno Sportel
// 1.1 31-1-2023 Add option to select multiwall run from ENK-MultiwallManager - Author: Anno Sportel


Unit (0.001, "mm");

Entity allTsls[]=Group().collectEntities(true, TslInst(), _kModel);
String multiwallRunNames[0];
Map multiwallRunDataSets[0];

for (int t = 0; t < allTsls.length();t++)
{
	TslInst tsl = (TslInst)allTsls[t];
	if (tsl.scriptName() == "ENK Multiwall Manager")
	{
		Map multiwallRuns = tsl.map().getMap("MultiwallRun[]");
		for (int r = 0; r < multiwallRuns.length(); r++)
		{
			if ( ! multiwallRuns.hasMap(r) || multiwallRuns.keyAt(r) != "MultiwallRun") continue;
			Map multiwallRunDataSet = multiwallRuns.getMap(r);
			String multiWallRunName = multiwallRunDataSet.getString("Summary");
			multiwallRunNames.append(multiWallRunName);
			multiwallRunDataSets.append(multiwallRunDataSet);
		}
		break;
	}
}

PropString multiwallRunName(0, multiwallRunNames, T("|Multiwall run|"));

PropDouble dVerticalOffset (0, U(4000), T("|Vertical offset between panels|"));
PropDouble dHorizontalOffset (1, U(0), T("|Horizontal offset between panels|"));

PropString sDimStyle(1, _DimStyles, T("|Dimension Style|"));
PropDouble dNewTextHeight(2, -1, T("|Text Height|"));

PropInt nColor(0, -1, T("|Text Color|"));

PropString groupingFormat(2, "", T("|Grouping format|"));
groupingFormat.setDescription(T("|Specifies the format for grouping the multi-elements|\n@(HSB_MultiWall.Content.GroupingKey)"));
	
	
if (_bOnInsert) {
	if (insertCycleCount()>1) 
	{
		eraseInstance();
		return;
	}
	
	showDialogOnce();

	_Pt0=getPoint(T("|Pick a point|"));

	return;
}

int multiwallRunIndex = multiwallRunNames.find(multiwallRunName, - 1);
if (multiwallRunIndex == -1)
{
	reportWarning(T("|Invalid multiwall run|"));
	return;
}
Map multwallRunDataSet = multiwallRunDataSets[multiwallRunIndex];
Entity singleElements[] = multwallRunDataSet.getEntityArray("SingleElements", "Element", "Element");

String multiElementNumbers[0];
String multElementGroupingKeys[0];
for (int e=0; e<singleElements.length(); e++)
{
	Element el=(Element)singleElements[e];
	Map mp=el.subMapX("hsb_Multiwall");
	
	if (mp.hasString("Number"))
	{
		String multiElementNumber = mp.getString("Number");
		if (multiElementNumbers.find(multiElementNumber) != -1) continue;
		
		multiElementNumbers.append(multiElementNumber);
		if (groupingFormat != "")
		{
			String groupingKey = el.formatObject(groupingFormat);
			multElementGroupingKeys.append(groupingKey);
		}
		else
		{
			multElementGroupingKeys.append("");
		}
	}
}

for(int s1=1;s1<multiElementNumbers.length();s1++){
	int s11 = s1;
	for(int s2=s1-1;s2>=0;s2--){
		if( multiElementNumbers[s11] < multiElementNumbers[s2] ){
			multiElementNumbers.swap(s2, s11);
			multElementGroupingKeys.swap(s2, s11);
			s11=s2;
		}
	}
}


for(int s1=1;s1<multElementGroupingKeys.length();s1++){
	int s11 = s1;
	for(int s2=s1-1;s2>=0;s2--){
		if( multElementGroupingKeys[s11] < multElementGroupingKeys[s2] ){
			multiElementNumbers.swap(s2, s11);
			multElementGroupingKeys.swap(s2, s11);
			s11=s2;
		}
	}
}

String firstMultiElementNumberInGroup[multiElementNumbers.length()];
String firstMultiElementNumberInCurrentGroup;
String currentMultElementGroupingKey = "";
for (int m = 0; m < multiElementNumbers.length(); m++)
{
	String multiElementNumber = multiElementNumbers[m];
	String multElementGroupingKey = multElementGroupingKeys[m];
	if (m == 0 || multElementGroupingKey != currentMultElementGroupingKey)
	{
		firstMultiElementNumberInCurrentGroup = multiElementNumber;
		currentMultElementGroupingKey = multElementGroupingKey;
	}
	firstMultiElementNumberInGroup[m] = firstMultiElementNumberInCurrentGroup;
}

for(int s1=1;s1<firstMultiElementNumberInGroup.length();s1++){
	int s11 = s1;
	for(int s2=s1-1;s2>=0;s2--){
		if( firstMultiElementNumberInGroup[s11] < firstMultiElementNumberInGroup[s2] ){
			firstMultiElementNumberInGroup.swap(s2, s11);
			multiElementNumbers.swap(s2, s11);
			multElementGroupingKeys.swap(s2, s11);
			s11=s2;
		}
	}
}

Display dp(-1);
Display dpText(nColor);
dpText.dimStyle(sDimStyle);

if (dNewTextHeight!=-1) {
	dpText.textHeight(dNewTextHeight);
}


dpText.draw("Multiwalls", _Pt0, _XW, _YW, 1,1);

CoordSys cs(_Pt0, _XW, _YW, _ZW);

double groupWidth = 0;
currentMultElementGroupingKey = "";
for (int m=0; m<multiElementNumbers.length(); m++) 
{
	String multiElementNumber = multiElementNumbers[m];
	String multElementGroupingKey = multElementGroupingKeys[m];
	if (m>0 && multElementGroupingKey != currentMultElementGroupingKey)
	{
		cs.transformBy(_YW * _YW.dotProduct(_Pt0 - cs.ptOrg()) + _XW * (groupWidth + dHorizontalOffset));
		dpText.draw(multElementGroupingKey, cs.ptOrg(), cs.vecX(), cs.vecY(), 1, -4);
		groupWidth = 0;
	}
	currentMultElementGroupingKey = multElementGroupingKey;
	if (m==0)
	{
		dpText.draw(multElementGroupingKey, cs.ptOrg(), cs.vecX(), cs.vecY(), 1, -4);
	}
	
	cs.transformBy(-_YW * dVerticalOffset);
	
	dpText.draw(multiElementNumbers[m], cs.ptOrg(), _YW, - _XW, 1, 3);
	
	Element elThisMW[0];
	int nThisSquence[0];
	CoordSys csElInMultiElements[0];
	
	//get all the element of this multiwall
	for (int e=0; e<singleElements.length(); e++) {
		Element el=(Element)singleElements[e];
		Map mp=el.subMapX("hsb_Multiwall");
		String sMultiwallNumber;
		if ( mp.hasString("Number")) {
			sMultiwallNumber=mp.getString("Number");
		}
		if (sMultiwallNumber==multiElementNumbers[m]) {
			elThisMW.append(el);
			nThisSquence.append(mp.getInt("Sequence"));
			Point3d ptElOrg=mp.getPoint3d("PtOrg");
			Vector3d vx=mp.getPoint3d("VecX");
			Vector3d vy=mp.getPoint3d("VecY");
			Vector3d vz=mp.getPoint3d("VecZ");
			vx.normalize();
			vy.normalize();
			vz.normalize();
			CoordSys csElInMultiElement(ptElOrg, vx, vy, vz);
			csElInMultiElements.append(csElInMultiElement);
		}
	}
	
	Line lineX(_Pt0, _XW);
	Line lineY(_Pt0, _YW);
	Point3d genBeamVertices[0];
	
	Map mpInformation;
	Map mp;
	for (int e=0; e<elThisMW.length(); e++) {
		Element el=elThisMW[e];
		GenBeam gbmAll[]=el.genBeam();
		CoordSys csElInMultiElement=csElInMultiElements[e];
		
		CoordSys csToMultiElement = el.coordSys();
		csToMultiElement.invert();
		csToMultiElement.transformBy(csElInMultiElement);
		csToMultiElement.transformBy(cs.ptOrg());
		
		mp.setString("Number", el.number());
		
		for (int i=0; i<gbmAll.length(); i++) {
			Entity gbm = (Entity) gbmAll[i];
			//GenBeam gbm = gbmAll[i];
			Body bd = ((GenBeam)gbm).envelopeBody();
			bd.transformBy(csToMultiElement);
			genBeamVertices.append(bd.allVertices());
			
			String sDispRep[]=gbm.dispRepNames();
			
			dp.color(gbm.color());
			//dp.elemZone(el, gbm.myZoneIndex(), 'Z');
			dp.draw(gbm, csToMultiElement, "hsbCAD Model"); // display the entity
		}
		
		// Draw element number under the single element.
		Point3d ptNumber = el.ptOrg();
		ptNumber.transformBy(csToMultiElement);
		dpText.draw(el.number(), ptNumber, _XW, _YW,1,-2);
	}
	
	Point3d genBeamVerticesX[] = lineX.orderPoints(genBeamVertices);
	Point3d genBeamVerticesY[] = lineY.orderPoints(genBeamVertices);
	
	if (genBeamVerticesX.length() > 0 && genBeamVerticesY.length() > 0)
	{
		double sizeX = _XW.dotProduct(genBeamVerticesX.last() - genBeamVerticesX.first());
		double sizeY = _YW.dotProduct(genBeamVerticesY.last() - genBeamVerticesY.first());
		
		if (sizeX > groupWidth)
		{
			groupWidth = sizeX;
		}
	}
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
      <str nm="COMMENT" vl="Add option to select multiwall run from ENK-MultiwallManager" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="1" />
      <str nm="DATE" vl="1/31/2023 7:43:35 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Tsl to draw multi elements created." />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="0" />
      <str nm="DATE" vl="1/31/2023 7:41:49 PM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End