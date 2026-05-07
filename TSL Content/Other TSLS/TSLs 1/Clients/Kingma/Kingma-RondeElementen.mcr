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

PropString sDimStyle(0, _DimStyles, T("Dimension style"));

PropDouble dOffSetDimElement(0, U(500), T("Offset elementmaat"));
PropDouble dOffSetDimTotal(1, U(1000), T("Offset totaalmaat"));

if( _bOnInsert ){
	_Pt0 = getPoint("Selecteer een punt");
	showDialogOnce();
	return;
}

Group arAllGroups[] = Group().allExistingGroups();
Group arGrpFloor[0];

for( int i=0;i<arAllGroups.length();i++ ){
	Group grp = arAllGroups[i];
	if( grp.namePart(1) == "" ){
		//Housegroup
		continue;
	}
	else if( grp.namePart(2) == "" ){
		//Floorgroup
		arGrpFloor.append(grp);
	}
	else{
		//Elementgroup
	}
}

double dRadius = U(5580);
Display dpDim(1);
dpDim.dimStyle(sDimStyle);

String strScriptName = "Kingma-RondElement";
Vector3d vecUcsX = _XU;
Vector3d vecUcsY = _YU;
Beam lstBeams[0];
//Element lstElements[0];
Point3d lstPoints[0];
int lstPropInt[0];
double lstPropDouble[0];
lstPropDouble.append(dOffSetDimElement);
lstPropDouble.append(dOffSetDimTotal);
String lstPropString[0];
lstPropString.append(sDimStyle);

for( int i=0;i<arGrpFloor.length();i++ ){
	Group grp = arGrpFloor[i];

	Entity arEnt[] = grp.collectEntities(TRUE, Element(), _kModelSpace);
	Element arEl[0];
	for( int j=0;j<arEnt.length();j++ ){
		Element el = (Element)arEnt[j];
		
		if( !el.bIsValid() ){
			continue;
		}
		
		arEl.append(el);
	}
	
	TslInst tsl;
	tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, arEl, lstPoints, lstPropInt, lstPropDouble, lstPropString);
}

eraseInstance();
#End
#BeginThumbnail

#End
