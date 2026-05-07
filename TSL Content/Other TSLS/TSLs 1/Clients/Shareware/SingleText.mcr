#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
18.06.2010  -  version 1.1


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Add a detail text to an element
/// </summary>

/// <insert>
/// through ElemText3d
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.01" date="18.06.2010"></version>

/// <history>
/// AS - 1.00 - 02.02.2004 - Pilot version
/// AS - 1.01 - 18.06.2010 -	Delete when deleteConstruction is done
/// </history>

Unit(1,"mm"); // script uses mm

PropString strText(0,"Test",T("Text"));

PropDouble dTextHeigth(1,U(50),T("TextHeigth"));

if (_bOnInsert) {
	_Element.append(getElement(T("Select Element")));
  	_Pt0 = getPoint(T("InsertPoint")); // select point
  	return;
}

Element el= _Element0; 
CoordSys csEl=el.coordSys();

if( _bOnElementDeleted )
	eraseInstance();

//align Pt0 to element
_Pt0 = _Pt0 - csEl.vecZ() * csEl.vecZ().dotProduct(_Pt0 - csEl.ptOrg());

assignToElementGroup(el,TRUE,0,'Z');
Display dp(1);

dp.textHeight(dTextHeigth);
dp.draw(strText, _Pt0,_XU,_YU,0,0,_kDevice);







#End
#BeginThumbnail



#End
