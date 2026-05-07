#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
17.08.2009  -  version 1.0


Doel:
Deze TSL wordt gekoppeld aan een viewport. Als er in het element dat in de viewport staat een hoek, anders dan 90º, is ten opzichte van de verticale lijn,
wordt dit getoond.
De TSL plaatst ook een doorsnede tekening als één van de buitenkanten van het element schuin is afgesneden.
In deze doorsnede tekening wordt de afstand tussen buiten en binnenplaat en de hoek weergegeven.
 
Variabelen in OPM:
-. Geen

Werking
De TSL wordt in de template geplaatst, en aan een viewport gekoppeld. Voor het plaatsen van de TSL moet er een viewport geselecteerd worden.












#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents

Unit(1,"mm");

//Used to set the dimensioning layout.
PropString sDimStyle(0,_DimStyles,T("Dimension style"));

int nColor = 25;
double dTxtHeight = U(12);

if (_bOnInsert) {
	Viewport vp = getViewport(T("Select a viewport.")); // select viewport
	_Viewport.append(vp);
	_Pt0 = getPoint(T("|Select a point|"));
	
	showDialog();
	return;
}

// do something for the last appended viewport only
if (_Viewport.length()==0){
	eraseInstance();
	return;
}
Viewport vp = _Viewport[0];

Element el = vp.element();
// check if the viewport has hsb data
if (!el.bIsValid()) return;

//Display
Display dp(25);
dp.dimStyle(sDimStyle);
dp.textHeight(dTxtHeight);

dp.draw(el.quantity(), _Pt0, _XW, _YW, 0, 0);
#End
#BeginThumbnail

#End
