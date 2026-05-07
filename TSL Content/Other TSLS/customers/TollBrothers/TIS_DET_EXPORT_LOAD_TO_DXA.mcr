#Version 8
#BeginDescription
Veriosn 2.0 This version will delete itself

Verison 1.1 Added a display
Version 1.0 Export load bearing info to dxa


















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 0
#KeyWords 
#BeginContents
U(1,"inch");
eraseInstance();


double dTolerance=U(.1);

// bOnInsert
if (_bOnInsert){
	
	//showDialogOnce("_Default");
	PrEntity ssE("\nSelect a set of elements",Element());
			if (ssE.go())
			{
				Entity ents[0]; 
				ents = ssE.set(); 
				// turn the selected set into an array of elements
				for (int i=0; i<ents.length(); i++)
				{
					if (ents[i].bIsKindOf(Wall()))
					{
						_Element.append((Element) ents[i]);
					}
				}
			}
	
	//PREPARE TO CLONING
	// declare tsl props 
	TslInst tsl;
	String sScriptName = scriptName();

	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
	Beam lstBeams[0];
	Entity lstEnts[1];
	Point3d lstPoints[1];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];


		
	for(int i=0; i<_Element.length();i++){
		lstEnts[0] = _Element[i];
		tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,lstPropInt, lstPropDouble,lstPropString );
	}
	eraseInstance();
	return;	
	
}//END if (_bOnInsert)

Element el=_Element[0];
if(!el.bIsValid()){
	eraseInstance();
}
ElementWallSF elSF=(ElementWallSF)el;
if(!elSF.bIsValid()){
	eraseInstance();
}
_Pt0=el.ptOrg();
Display dp(-1);
PLine pl(_Pt0,_Pt0+U(.1)*el.vecY());
dp.draw(pl);

//make sure only one is added per element
TslInst tslElAll[] = el.tslInstAttached();
for ( int i = 0; i < tslElAll.length(); i++){
	if ( tslElAll[i].scriptName() == _ThisInst.scriptName() && tslElAll[i].handle() != _ThisInst.handle())
	{	
		Element elTsl=tslElAll[i].element();
		String strEl;
		
		if(elTsl.bIsValid())strEl=elTsl.number();
		
		if(strEl==el.number()){
			eraseInstance();
			return;
		}
	}
}


int nload=elSF.loadBearing();

_Map.setInt("LOAD BEARING",nload);

assignToElementGroup(el,TRUE,0,'Z');
dxaout("LOAD BEARING",nload);
exportWithElementDxa(el);

setDependencyOnEntity(el);






#End
#BeginThumbnail


#End
