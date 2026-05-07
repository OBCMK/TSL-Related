#Version 7
#BeginDescription
AJ



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
PropInt nColor (0,130,T("Color"));
PropInt nTextH (1,5,T("Text Height"));

if(_bOnInsert)
{
	showDialogOnce();
	if (insertCycleCount()>1) { eraseInstance(); return; }
	PrEntity ssE(T("Please select Element"),Element());
 	if (ssE.go())
	{
 		Entity ents[0];
 		ents = ssE.set();
 		for (int i = 0; i < ents.length(); i++ )
		 {
 			Element el = (Element)ents[i];
 			_Element.append(el);
 		 }
 	}
 	if (_Element.length()== 0)eraseInstance();
	return;
}

Display dp(nColor);
dp.dimStyle(sDimStyle);
dp.textHeight(nTextH);

for (int i=0; i<_Element.length(); i++)
{
	ElementLog el=(ElementLog) _Element[i];
	if (!el.bIsValid()) continue;
	
	Beam bm[]=el.beam();
	if (bm.length() <1) continue;
	
	for (int k=0; k<bm.length(); k++)
	{
		Map map = bm[k].subMap("Amerlink");
		String str1 = map.getString("NOTCH_1");
		String str2 = map.getString("NOTCH_2");
		String strMessage= str1 + " / " + str2;
	
	
		Vector3d vecTextZ= el.vecY();
		Vector3d vecTextX= el.vecX();

		Point3d ptCenter=bm[k].ptCen();

		dp.draw( strMessage, ptCenter, vecTextX, vecTextZ, 0,0);
	}
}





#End
#BeginThumbnail


#End
