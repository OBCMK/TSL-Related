#Version 7
#BeginDescription
Version 1.0   13.10.2006   th@hsbCAD.de
   - definiert Artikelnummern von Stäben oder Platten und speichert diese in einer XML-Datei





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
U(1,"m");
PropString sArt(0,"", T("Article"));

if (_bOnInsert)
{
	showDialog();
	_GenBeam.append(getGenBeam());
	
	double dL, dW, dH;
	dL = _GenBeam[0].dL();
	dW = _GenBeam[0].dH();
	dH = _GenBeam[0].dW();	
	
	Map mapArticle;
	Map mapData, mapMaterial;
	mapData.setDouble("Length", dL);
	mapData.setDouble("Width", dW);
	mapData.setDouble("Height", dH);	
	mapData.setDouble("Volume", _GenBeam[0].volume());
	mapMaterial.setString("Material", _GenBeam[0].name("material"));
	
//read entire map
	_Map.readFromXmlFile(_kPathHsbCompany + "\\Articles\\FHAVWandArticles.xml");

// read beam and sheet map if existant
	Map mapSheet, mapBeam;
	if (_Map.hasMap("Beam"))
		mapBeam = _Map.getMap("Beam");
		
	if (_Map.hasMap("Sheet"))
		mapSheet = _Map.getMap("Sheet");
		
// check for type beam/sheet
	if (_GenBeam[0].bIsKindOf(Beam()))
		mapBeam.setMap(sArt, mapData);
		
	else if (_GenBeam[0].bIsKindOf(Sheet()))	
		mapSheet.setMap(sArt, mapMaterial);
		
	else
	{
		eraseInstance();
		return;	
	}	
	
// write the data to the database	
	_Map.setMap("Beam", mapBeam);	
	_Map.setMap("Sheet", mapSheet);	
	_Map.writeToXmlFile(_kPathHsbCompany + "\\Articles\\FHAVWandArticles.xml");	
	eraseInstance();
}



	

	
	





#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0```0`!``#__@`N26YT96PH4BD@2E!%1R!,:6)R87)Y
M+"!V97)S:6]N(%LQ+C4Q+C$R+C0T70#_VP!#`%`W/$8\,E!&049:55!?>,B"
M>&YN>/6ON9'(________________________________________________
M____VP!#`55:6GAI>.N"@NO_____________________________________
M____________________________________Q`&B```!!0$!`0$!`0``````
M`````0(#!`4&!P@)"@L0``(!`P,"!`,%!00$```!?0$"`P`$$042(3%!!A-1
M80<B<10R@9&A""-"L<$54M'P)#-B<H()"A87&!D:)28G*"DJ-#4V-S@Y.D-$
M149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@X2%AH>(B8J2DY25EI>8
MF9JBHZ2EIJ>HJ:JRL[2UMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KAXN/DY>;G
MZ.GJ\?+S]/7V]_CY^@$``P$!`0$!`0$!`0````````$"`P0%!@<("0H+$0`"
M`0($!`,$!P4$!``!`G<``0(#$00%(3$&$D%1!V%Q$R(R@0@40I&AL<$)(S-2
M\!5B<M$*%B0TX27Q%Q@9&B8G*"DJ-38W.#DZ0T1%1D=(24I35%565UA96F-D
M969G:&EJ<W1U=G=X>7J"@X2%AH>(B8J2DY25EI>8F9JBHZ2EIJ>HJ:JRL[2U
MMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KBX^3EYN?HZ>KR\_3U]O?X^?K_P``1
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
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
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%NTE&PJQQMY_"LIK6XR"9U>4L
MHP#5Q5D(CJ@"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
*`H`*`"@`H`#_V0*`
`






#End
