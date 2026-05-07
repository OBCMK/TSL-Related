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

Unit(1,"mm");
double dEps = U(0.1);

PropString sElName(0,"",T("Element name"));
PropDouble dTextHeight(0, U(50), T("Text height"));

if( _bOnInsert ){
	PrEntity ssE("Select a set of beams", Beam());
	
	if( ssE.go() ){
		_Beam.append( ssE.beamSet() );
		reportMessage(_Beam.length() + T(" beams selected"));
	}
	
	showDialogOnce();
}

if( _Beam.length() == 0 ){eraseInstance(); return;}

Group grpCurrent = _kCurrentGroup;
if( grpCurrent.namePart(0) == ""){
	reportError("No current group selected.");
}
else if( grpCurrent.namePart(1) == "" || grpCurrent.namePart(2) != "" ){
	reportError("Set group current at floor level.");
}
else{
	reportMessage("Element is added to " + grpCurrent.name());
}


Group grpNew = grpCurrent.name() + "\\" + sElName;

if( _bOnInsert ){
//	grpNew.dbCreate();
	return;
}

Beam arBm[0];
arBm.append(_Beam);

Body bdEl;
for(int i=0;i<arBm.length();i++){
	Beam bm = arBm[i];
	
//	grpNew.addEntity(bm, TRUE, 0, 'Z');
	
	bdEl.addPart(bm.realBody());
}
_Pt0 = bdEl.ptCen();

PlaneProfile ppEl = bdEl.extractContactFaceInPlane( Plane(_Pt0, _ZU), U(1000) );
PLine arPlEl[] = ppEl.allRings();
int arBIsOpening[] = ppEl.ringIsOpening();

Display dp(-1);
PLine plEl;
for(int i=0;i<arPlEl.length();i++){
	PLine pl = arPlEl[i];
	if( !arBIsOpening[i] ){
		dp.draw(pl);
		plEl = pl;
	}
}

dp.textHeight( dTextHeight );
dp.draw( sElName, _Pt0, _XW, _YW, 0, 0, _kDevice);

//grpNew.addEntity(_ThisInst);

ElementRoof elNew;
elNew.dbCreate(grpNew, plEl);

Group grpEl[] = elNew.groups();
if( grpEl.length() == 0 ){eraseInstance(); return;}

for(int i=0;i<arBm.length();i++){
	Beam bm = arBm[i];
	
	grpEl[0].addEntity(bm, TRUE, 0, 'Z');
}
eraseEntity();

#End
#BeginThumbnail



#End
