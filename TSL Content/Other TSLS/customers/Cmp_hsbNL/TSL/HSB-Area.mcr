#Version 7
#BeginDescription

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents

PropString sAreaName(0, "Area name", T("Area name"));
PropString sDimStyle(1, _DimStyles, T("Dimension style"));

PropString sHatchPattern(2, _HatchPatterns, T("Hatch pattern"));
PropDouble dHatchScale(0,U(10),T("Pattern scale"));
PropDouble dAngleInDegrees(1, 30, T("Angel of pattern [degrees]"));

PropInt nAreaColor(0, 1, T("Area color"));


if( _bOnInsert ){
	Entity ent = getEntPLine(T("Select a closed polyline that describes the area"));
	_Entity.append(ent);
	_Map.setEntity(ent.handle(),ent);
	_Map.setInt("int"+ent.handle(), FALSE);
	
	EntPLine entPLine = (EntPLine)ent;
	PLine plSelected = entPLine.getPLine();
	_Pt0 = Body(plSelected, _ZU).ptCen();
	
	showDialogOnce("|_Default|");
	return;
}
if( _Entity.length() == 0 ){eraseInstance(); return;}

EntPLine arEntPLine[0];
PLine arPLine[0];
int arBSubtract[0];//first PLine is the outer PLine
//return;
for( int i=0;i<_Map.length();i++ ){
	if( _Map.hasEntity(i) ){
		Entity ent = _Map.getEntity(i);
		EntPLine entPLine = (EntPLine)ent;
		
		if( entPLine.bIsValid() ){
			if( _Map.hasInt("int"+_Map.keyAt(i)) ){
				setDependencyOnEntity(entPLine);
				arPLine.append(entPLine.getPLine());
				arBSubtract.append(_Map.getInt("int"+_Map.keyAt(i)));
			}
		}
		else{
			if( _Map.hasInt("int"+_Map.keyAt(i)) ){
				_Map.removeAt("int"+_Map.keyAt(i), TRUE);
			}
			_Map.removeAt(i, TRUE);
			i=-1;
		}
	}
}

//add special context menu action to trigger the regeneration of the constuction
String sTriggerAddArea = T("Add area");
addRecalcTrigger(_kContext, sTriggerAddArea );
String sTriggerSubtractArea = T("Subtract area");
addRecalcTrigger(_kContext, sTriggerSubtractArea );

if( _kExecuteKey==sTriggerAddArea ){
	Entity ent = getEntPLine(T("Select a closed poly line that describes the area to add"));
	EntPLine entPLine = (EntPLine)ent;
	_Entity.append(entPLine);
	_Map.setEntity(entPLine.handle(),entPLine);
	_Map.setInt("int"+entPLine.handle(), FALSE);
	setDependencyOnEntity(entPLine);
	arPLine.append(entPLine.getPLine());
	arBSubtract.append(FALSE);
}
if( _kExecuteKey==sTriggerSubtractArea ){
	Entity ent = getEntPLine(T("Select a closed poly line that describes the area to remove"));
	EntPLine entPLine = (EntPLine)ent;
	_Entity.append(entPLine);
	_Map.setEntity(entPLine.handle(),entPLine);
	_Map.setInt("int"+entPLine.handle(), TRUE);
	setDependencyOnEntity(entPLine);
	arPLine.append(entPLine.getPLine());
	arBSubtract.append(TRUE);
}

if( arPLine.length() != arBSubtract.length() ){
	reportError(T("Different length of internal lists!"));
}

//Sort PLines on bSubtract (add first)
int nSort;
PLine plSort;
//Sort OKR beams on height
for(int s1=1;s1<arBSubtract.length();s1++){
	int s11 = s1;
	for(int s2=s1-1;s2>=0;s2--){
		if( arBSubtract[s2] > arBSubtract[s11] ){
			nSort = arBSubtract[s2];				arBSubtract[s2] = arBSubtract[s11];				arBSubtract[s11] = nSort;
			plSort = arPLine[s2];					arPLine[s2] = arPLine[s11];						arPLine[s11] = plSort;

			s11=s2;
		}
	}
}


PlaneProfile ppArea;
for( int i=0;i<arPLine.length();i++ ){
	PLine pl = arPLine[i];
	int bSubtract = arBSubtract[i];
	
	ppArea.joinRing(pl, bSubtract);
}

Hatch hatchArea(sHatchPattern, dHatchScale);
hatchArea.setAngle(dAngleInDegrees);

Display dp(nAreaColor);
dp.draw(ppArea, hatchArea);

Display dpTxt(-1);
dpTxt.dimStyle(sDimStyle);
dpTxt.draw(sAreaName, _Pt0,_XW,_YW, 0, 0);

#End
#BeginThumbnail

#End
