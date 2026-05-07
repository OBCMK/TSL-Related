#Version 8
#BeginDescription


#End
#Type O
#NumBeamsReq 1
#NumPointsGrip 1
#DxaOut 1
#ImplInsert 0
#FileState 0
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
PropDouble dDiameter(0,U(70),T("Diameter"));
if( _PtG.length()==0 || _Beam.length()==0 ){eraseInstance(); return;}
Drill drill( _Pt0, _PtG[0], .5 * dDiameter);
_Beam0.addTool(drill);

Element el = _Beam0.element();
if( el.bIsValid() )
	assignToElementGroup(el, TRUE, 0, 'T');

#End
#BeginThumbnail


#End
