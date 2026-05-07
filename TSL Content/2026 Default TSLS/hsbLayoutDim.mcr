#Version 8
#BeginDescription
DE erzeugt Bemassungen im Layout
EN creates dimlines in paperspace

version  value="1.80" date="20sep16" author="florian.wuermseer@hsbcad.com"> 
collect beams by beamtype corrected






















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 80
#KeyWords elements; dimensioning; layout
#BeginContents
/// History
///<version  value="1.80" date="20sep16" author="florian.wuermseer@hsbcad.com"> collect beams by beamtype corrected </version>
///<version  value="1.79" date="24jun16" author="thorsten.huck@hsbcad.com"> dimension mode 'all' on sips and sheets fixed </version>
///<version  value="1.78" date="26nov15" author="thorsten.huck@hsbcad.com"> margin bodies will be extended by its width if start value = 0 </version>
///<version  value="1.77" date="23oct15" author="thorsten.huck@hsbcad.com"> margin bodies completely revised </version>
///<version  value="1.76" date="25mar15" author="th@hsbCAD.de"> properties are now categorized </version>
///<version  value="1.75" date="20mar15" author="th@hsbCAD.de"> supports multiple tsl names </version>
///<version  value="1.74" date="18mar15" author="th@hsbCAD.de"> bugfix beam dimensions introduced 1.72 </version>
///<version  value="1.73" date="23feb15" author="th@hsbCAD.de"> bugfix zone reference </version>
///<version  value="1.72" date="02jan15" author="th@hsbCAD.de"> performance enhanced </version>
///<version  value="1.71" date="02sep13" author="th@hsbCAD.de"> dimpoints outside of viewport can be permanently disabled/enabled on custom context request </version>
///<version  value="1.70" date="25feb13" author="th@hsbCAD.de"> tsl dimensioning supports include/exclude colors, include colors have priority over exclude colors</version>
///<version  value="1.69" date="15feb13" author="th@hsbCAD.de"> bugfix tsl dimensioning of non mapped tsl's </version>
///<version  value="1.68" date="05jul12" author="th@hsbCAD.de"> property 'Show Offsets' will display a negative value if the sheet is cut back in relation to the reference </version>
///<version  value="1.67" date="05jul12" author="th@hsbCAD.de"> bugfix (introduced 1.62) when filtering tsl dimpoints to margin</version>
///<version  value="1.66" date="05jul12" author="th@hsbCAD.de"> all dummies will ignored for dimensioning</version>
///<version  value="1.65" date="15jun12" author="th@hsbCAD.de"> new scale factor property introduced to allow scaling to dwg independent unit when using autoscale property</version>
///<version  value="1.64" date="15jun12" author="th@hsbCAD.de"> beam dimensioning rhomb shaped elements enhanced</version>
///<version  value="1.63" date="29may12" author="th@hsbCAD.de"> dimensioning of tsl based openings of sheetings enhanced</version>
///<version  value="1.62" date="02may12" author="th@hsbCAD.de"> dimpoints outside of viewport are ignored. this enables its usage in detail view ports</version>
///<version  value="1.61" date="16apr12" author="th@hsbCAD.de">bugfix tsl and sheet dim</version>
///<version  value="1.60" date="20mar12" author="th@hsbCAD.de">bugfix element roof zone 0 left/right dim</version>
///<version  value="1.59" date="12mar12" author="th@hsbCAD.de">bugfix ordering points exclude color</version>
///<version  value="1.58" date="16feb12" author="th@hsbCAD.de">new property to include/exclude entities with a given code</version>
///<version  value="1.57" date="28oct11" author="th@hsbCAD.de">new property to include entities with a given label</version>
/// Version 1.56   th@hsbCAD.de   24.03.2011
/// debug message suppressed
/// Version 1.55   th@hsbCAD.de   12.11.2010
/// TSL dimensioning supports exclude color settings
/// Version 1.54   th@hsbCAD.de   29.11.2010
/// BLOCK Element-groups are ignored to detect room dimensions
/// Version 1.53   01.07.2010	th@hsbCAD.de
/// bugfix room dimensions
/// Version 1.52   16.06.2010	th@hsbCAD.de
/// New option to display only the extremes of a dimline. 
///    If the option 'Extremes Dimensioning' is set to one of the exclusive options only the extreme dimension is displayed
/// Improved element reference dimensioning for wall elements
///    The outline of an element is used to display an element reference.
///    If the element outline embraces also zones which have an internal thickness of zero 
///    the outline is modified as if the outline would not contain these zones. This enables to display
///    the correct element length also on mitred elements if it contains zones with a thickness of zero
/// Version 1.51   07.05.2010	th@hsbCAD.de
/// bugfix room dimensions
/// Version 1.50   29.04.2010	th@hsbCAD.de
/// bugfix II TSL dimensioning filters those tsl's which have a public coordinate system (vx,vy,vz) and do not align with the 
/// X-direction of the dimline
/// Version 1.49   16.04.2010	th@hsbCAD.de
/// bugfix TSL dimensioning filters those tsl's which have a public coordinate system (vx,vy,vz) and do not align with the 
/// X-direction of the dimline
/// Version 1.48   07.04.2010	th@hsbCAD.de
/// bugfix display opening size
/// bugfix XY orientation of beam dimensioning
/// Version 1.47   06.04.2010	th@hsbCAD.de
/// TSL dimensioning filters those tsl's which have a public coordinate system (vx,vy,vz) and do not align with the 
/// X-direction of the dimline
/// Version 1.46   29.03.2010	th@hsbCAD.de
/// dimpoints of attached TSL's pLayoutDimX (X=U,O,L,R,M) published
/// Version 1.45   12.02.2010	th@hsbCAD.de
/// bugfix reference points
/// Version 1.44   05.02.2010	th@hsbCAD.de
/// margins enhanced
/// Version 1.43   22.01.2010	th@hsbCAD.de
/// Element reference and zone dimensioning for roof elements enhanced
/// Version 1.42   11.01.2010	th@hsbCAD.de
/// bugfix left/right sheets
/// Version 1.41   02.12.2009	th@hsbCAD.de
/// bugfix sips
/// Version 1.40   02.12.2009	th@hsbCAD.de
/// bugfix TSL dimensioning with margins
/// Version 1.39   01.12.2009	th@hsbCAD.de
/// new property "Show Offsets" will show the offsets on each edge of a given zone to an outer contour. The outer 
/// contour can be derived from the frame (zone 0) or from the element outline
/// Version 1.38   13.11.2009	th@hsbCAD.de
/// bugfix 'bearing points'
/// bugfix an outer contoursheeting dimension
/// VerCAD.de
/// new option object to dim 'bearing points'
/// this option is designed for floor elements. it will display dimpoints of underlaying walls as well as objects which do not 
/// belong to the floor group but are perpendicular to the dimension direction and interscting the designated zone.
/// i.e. a load bearing steel profile bearing the floor element will result in dimpoints at the floor element
/// Version 1.36   05.11.2009	
/// functionality of filter margins extended for filtered tsl's
/// Version 1.35   05.11.2009	th@hsbCAD.de
/// Room dimensioning in conjunction with floor elements collects only wall elements which intersect the floor element contour
/// Version 1.34   14.10.2009	th@hsbCAD.de
/// new property 'Reference by' allows to set the reference points by the outline of the element or by the extreme points of a zone
/// properties reordered
/// ordering of the dimpoints is now dependent from the WCS in paperspace and not from the ECS in Modelspace. This allows to swap X and Y
/// of elements in paperspace
/// Version 1.33   01.10.2009	th@hsbCAD.de
/// ElementRoof Openings appended
/// Version 1.32   10.09.2009	th@hsbCAD.de
/// bugfix
/// Version 1.31   10.09.2009	th@hsbCAD.de
/// Dimension objects can be combined with TSL's to be dimensioned. If a valid TSL name is given the appropriate dimpoints
/// will be added to the dimline
/// Version 1.30   04.08.2009	th@hsbCAD.de
/// format of opening description is now dependent from actual dimstyle
/// offset at openings for all zones fixed
/// Version 1.29   28.07.2009	th@hsbCAD.de
/// requires hsbCAD 2009+ or higher
/// new option to dimension sips
/// Version 1.28   28.07.2009	th@hsbCAD.de
/// bugfix: display of opening offsets in mirrored views corrected
/// Version 1.27   10.07.2009	th@hsbCAD.de
/// new property 'Autoscale Dimline ' to enable/disable the scaling of the dimension. Default = AutoScale Yes
/// Version 1.26   25.05.2009	th@hsbCAD.de
/// Property 'Exclude entities with color' enhanced. Multiple entries can be entered by adding a semikolon as separator
/// NOTE: to avoid an 'X' to be displayed as missing property one has to reinsert the tsl if the tsl was attached to a viewport
/// with any version before 1.25
/// Version 1.25   22.05.2009	th@hsbCAD.de
/// Translation issue fixed
/// Version 1.24   04.07.2008   th@hsbCAD.de
/// DE   Raumbemassung: Extrempunkte des Deckenelementes ergänzt
/// EN   Rooms: Extreme points of floor element appended
/// Version 1.23   03.07.2008   th@hsbCAD.de
/// DE   - neue Option 'Räume'
///    - ist das aktuelle Element ein Wandelement, so werden alle anschließenden
///      Wände vermaßt
///    - ist das Element ein Deckenelement, so werden alle Elemente unterhalb des
///      Deckenelementes vermaßt, welche sich mindestens um 10mm mit der gewählten
///      Zone des Elementes verschneiden
///    - Räume werden nur in der horizontalen Maßkette vermaßt. Jegliche Filterfunktionen
///      dieses TSL's haben bei dieser Option keine Auswirkung
/// EN   - new option 'Rooms'
///    - if the current element is of type wall element all connected elements will be dimensioned
///    - if the current element is of type floor element each wall element below this element
///      will be dimensioned if it has an intersection of at least 10mm with selected zone of the
///      main element
///    - Room dimensions are only shown in the horizontal dimension chain. All filter functionality
///      of this tsl is deactivated for this option
/// Version 1.22   05.06.2008   th@hsbCAD.de
/// DE   - Bemassung auschließlich 'Stab-Paket' verbessert
/// EN   - dimensioning of 'Beampacks' without TSL filtering fixed
/// Version 1.21   17.05.2008   th@hsbCAD.de
/// DE   neues Bemassungsobjekt 'Stab-Paket' ermlicht die Bemassung von Paketen.
///    Diese Option ist begrenzt auf senkrecht zur Elementebene angeordnete Stäbe. Stäbe,
///    welche von der Paketbemassung ausgeschlossen werden sollen können ・er die
///    neue Option 'Paket-Ausschluß durch Stabart' definiert werden
///    Die Paketbemassung unterst・zt nicht die Filtermethoden nach Bauteilfarbe
/// EN   new object to dimension 'Beam Pack'. This option is limited to beams which
///    are perpendicular to the element axis. You can exclude beams from being packed by
///    the new option 'Exclude Beams by Type for Packs'
///    Beam Packs do not support the filter methods by color.
/// 
/// ***************** Version hsbCAD 2009 required*******************
/// 
/// 
/// Version 1.20   17.05.2008   th@hsbCAD.de
/// DE   neue Option um die Ausrichtung von Zwischenmaßen und Kettenmaßen festzulegen
///    neue Option um Stäbe nach Typ zu filtern
///    zentrische Bemassung korrigiert
/// EN   new option to set delta dims on top
///    new option to filter beamtypes
///    center dim fixed
/// Version 1.19   06.05.2008   th@hsbCAD.de
/// DE   neue Option der ﾖffnungsbemassung erlaubt Vorsprungsmaße je ﾖffnungsseite (keine geschweiften Konturen)
/// EN   new option of opening dimensioning allows offset dimensioning of individual opening edges
/// Version 1.18   06.05.2008   th@hsbCAD.de
/// DE   neue Eigenschaft 'Exklusivfarbe' filtert die Bemassungsobjekte nach gewählten Farben.
///      Die zu filternden Farben werden mit einem ';' getrennt
/// EN   new property 'Exclusive Color' enables filtering of entities with certain colors
///      Separate multiple colors with the character ';'
/// Version 1.18   01.10.2007   th@hsbCAD.de
/// DE  Stäbe die nicht in Zone 0 liegen werden nun auch in der Länge vermaßt
/// EN Beams which are not in zone 0 are dimensioned in length
/// Version 1.17   16.07.2007   th@hsbCAD.de
/// DE  Zone 0 als Plattenzone ergänzt
///    Stäbe in Plattenzonen können vermaßt werden
///    HINWEIS: f・ Instanzen, welche mit 舁teren Versionen dieses TSL's eingef・t
///    wurden muß die Eigenschaft 'ZONE' angepaßt werden
/// EN   zone 0 added to sheeting zones
///    beams in sheeting zones can be dimenioned
///    NOTE: the property 'zone' must be adjusted for instances of this tsl
///    which have been inserted with a previous release
/// Version 1.16   09.07.2007   th@hsbCAD.de
/// DE neues Bemassungsobjekt 'ﾖffnung' ergänzt
/// EN new dimension object 'opening' added
/// Version 1.15   05.02.2007   th@hsbCAD.de
/// DE  bugFix Referenzpunkte
/// EN  bugFix reference points
/// Version 1.14   10.01.2007   th@hsbCAD.de
/// DE neuer Objekttyp zur Blockbohlenvermaßung ergänzt
///    - es werden alle Standardblockverkämmungen in der horizontalen Maßkette
///      zentrisch vermaßt
///    - Bohlen werden nun auch horizontal bemaßt
///    - ﾖffnungsgren werden optional angezeigt
///    - automatische Bemassungsskalierung ergänzt
///    - neue Option zur Darstellung der Anschlußwände
/// EN   new object type for log dimensioning
///    - all hsbCAD standard notches will be detected and dimensioned on the
///      center of the tool
///    - logs will now also be dimensioned on the horizontal dimline
///    - optional display of opening sizes
///    - automated dimensioning scaling added
///    - new option for connecting walls
/// Version 1.10   22.02.2006   th@hsbCAD.de
///    - Leserichtung der Bemassungsketten verbessert
/// Version 1.9   10.02.2006   th@hsbCAD.de
///    - neue Option um alle Bemassungspunkte (insbesondere bei Platten) zu bemassen
/// Version 1.8   04.11.2005   th@hsbCAD.de
///    - die Anzeige der Maßketten erfordert mindestens einen Bemassungspunkt in
///      der gewählten Zone
///    - die Maßkette wird immer auf Layer 0 gezeichnet
/// Version 1.7   04.07.2005   th@hsbCAD.de
///    - Berechnung der Referenz- und Maßpunkte erweitert
/// Version 1.6   21.06.2005   th@hsbCAD.de
///    - TSL-Bemassungen werden nur bei vorhandenen TSL's angezeigt
///    - Exrtrempunkte werden korrekt bemaßt
/// Version 1.5   31.05.2005   th@hsbCAD.de
///    - bugFix: Lesbarkeit bei gespiegelten Ansichtsfenstern
///    - neue Option 'Maßketten' ermlicht die Darstellung einer Objekt- und/oder
///      Gesamtmaßkette
///    - die Option 'Ausschlußfarbe' wirkt sich nun auch auf die Referenzzone aus
/// Version 1.4   30.05.2005   th@hsbCAD.de
///    - Filtergrenzen und Ausschlußfarbe ergänzt
///    - Bemassungsalgorhytmus f・ die Bemassungsseiten 'links, rechts und
///      beide' geändert
/// Version 1.3   24.05.2005   th@hsbCAD.de
///    - 'TSL-Filter' bugFix
/// Version 1.2   24.05.2005   th@hsbCAD.de
///    - 'TSL'-Bemassungen erhalten als Beschriftung den Namen des TSL's, wenn kein
///      Alias eingegeben wurde
/// Version 1.1   24.05.2005   th@hsbCAD.de
///    - vertikale und horizontale Maßketten können einzelnd dargestellt werden
///    - Rahmen ist Referenzzone f・ Plattenzonen
///    - Option 'TSL' interpretiert jetzt beliebig viele Punkte des gefilterten TSL's
///      Die Punkte des gefilterten TSLs m・sen im Map des TSL's mit der Syntax
///      'ptExtraDim<n>'
///      gespeichert werden (n ist der fortlaufende Zähler beginnend bei 0)


// // ########################################################################
// Script			:  hsbCAD Layout-Bemassung
// Description	: creates dimlines in paperspace
// Author		: th@hsbCAD.de
// Date			: 24.05.2005
// ------------------------------------------------------------------------------------------------------------------------------------
// Changes:
// ---------------
// Date		Change By		Description
// ------------------------------------------------------------------------------------------------------------------------------------
// 10.01.07	th@hsbCAD.de	log dims added
// 10.01.07	th@hsbCAD.de	opening size added
// 10.01.07	th@hsbCAD.de	automatic scaling added
// 10.01.07	th@hsbCAD.de	connecting walls added
// 05.02.07	th@hsbCAD.de	bugfix reference points
// #########################################################################




//basics and props
	Unit(1,"mm"); // script uses mm
	double dEps=U(.1);
	
	int nDebugTsl=true;
	
	String sArNY[] = { T("|No|"), T("|Yes|")};	
	String sPropDesc = T("|Separate multiple entries by|")+ " ' ;'";


	String sArDimObj[] = {T("|Beams|"), T("|Sheets or Sips|"), T("|TSL|"), T("|Logs|"), T("|Openings|"), T("|Beam Packs|"),T("|Rooms|"),T("|Bearing Points|")};
	PropString sDimObj(5, sArDimObj, T("|Objects to dim|"));
	String sArReferenceBy[] = {T("|Element|"), T("|Zone|")+ " -5", T("|Zone|")+ " -4", T("|Zone|")+ " -3", T("|Zone|")+ " -2", T("|Zone|")+ " -1", T("|Zone|")+ " 0", 
		T("|Zone|")+ " 1", T("|Zone|")+ " 2", T("|Zone|")+ " 3", T("|Zone|")+ " 4", T("|Zone|")+ " 5"};
	PropString sReferenceBy(20, sArReferenceBy, T("|Reference Objects|"),6);
	int nArZn[] = {-5,-4,-3,-2,-1,0,1,2,3,4,5};
	PropInt nZn(1,nArZn, T("|Zone|"),4);	
	
	PropString sTSLName(9, "", T("|TSL Name|"));	
	sTSLName.setDescription(sPropDesc);
	
	String sArShowOpSize[] = {T("|None|"),T("|Size|"),T("|Elevations|"), T("|Offsets|"), T("|Size|") + " & " + T("|Elevations|"),T("|Size|") + " & " + T("|Offsets|"),T("|Elevations|") + " & " +  T("|Offsets|"), T("|All|")};
	PropString sShowOpSize(11, sArShowOpSize, T("|Show size of openings|"));	
	
	PropString sShowConnectingElements(12, sArNY, T("|Show connecting elements|"));


// category dimension
	String sCategoryDimension = T("|Dimension|");	
	String sArShowOffsetsAngles[] = {T("|None|"),T("|Offsets to frame|"),T("|Offsets to Element|")};
		//,T("|Offsets to frame|") + " + "+ T("|Angles|"),T("|Offsets to Element|") + " + " +T("|Angles|")};
	PropString sShowOffsetsAngles(21, sArShowOffsetsAngles, T("|Show Offsets|")); 							sShowOffsetsAngles.setCategory(sCategoryDimension );
		
	String sArDimDir[] = {T("|Horizontal|"), T("|Vertical|"), T("|Horizontal|") + " + "+T("|Vertical|")};
	PropString sDimDir(1,sArDimDir, T("|Alignment|"));															sDimDir.setCategory(sCategoryDimension );

	//String sArChains[] = {T("Object"), T("Extremes"), T("Both")};
	//PropString sChains(10,sArChains, T("Dimlines"));
	//int nChain = sArChains.find(sChains,0);
	
	String sArDisplayMode[] = {T("|Parallel|"),T("|Perpendicular|"),T("|None|")};
	PropString sDisplayModeDelta(2,sArDisplayMode,T("|Delta|") + " " + T("|Dimensioning|"));					sDisplayModeDelta.setCategory(sCategoryDimension );
	PropString sDisplayModeChain(3,sArDisplayMode,T("|Chain|") + " " + T("|Dimensioning|"));					sDisplayModeChain.setCategory(sCategoryDimension );
	String sArDisplayOnTop[] = {T("|No|"),T("|Horizontal|"),T("|Vertical|"),T("|Both|")};	
	PropString sDisplayOnTop(14,sArDisplayOnTop,"   " + T("|Swap Side of Delta and Chain|"));					sDisplayOnTop.setCategory(sCategoryDimension );
	int nDisplayOnTop = sArDisplayOnTop.find(sDisplayOnTop,0);	
	
	String sArDisplayModeExtremes[] = {T("|Parallel|"),T("|Perpendicular|"),T("|None|"),T("|Parallel|") + " " + T("|exclusive|"),T("|Perpendicular|") + " " + T("|exclusive|")};
	PropString sDisplayModeExtremes(10,sArDisplayModeExtremes,T("|Extremes|") + " " + T("|Dimensioning|"));	sDisplayModeExtremes.setCategory(sCategoryDimension );
	int nDisplayModeExtremes = sArDisplayModeExtremes.find(sDisplayModeExtremes,2);

	String sArDisplayOnTopExtremes[] = {T("|No|"),T("|Horizontal|"),T("|Vertical|"),T("|Both|")};	
	PropString sDisplayOnTopExtremes(15,sArDisplayOnTopExtremes,"   " + T("|Swap Side of Extremes|"));		sDisplayOnTopExtremes.setCategory(sCategoryDimension );
	int nDisplayOnTopExtremes = sArDisplayOnTopExtremes.find(sDisplayOnTopExtremes,0);

// category sorting 
	String sCategorySorting = T("|Sorting|");		
	int nArDimType[] = {_kLeft, _kRight, _kLeftAndRight, _kCenter,4};
	String sArDimType[] = {T("|Left|"), T("|Right|"), T("|Left & Right|"), T("|Center|"), T("|All|")};
	PropString sDimType(8,sArDimType, T("|Collect dimpoints|"));			sDimType.setCategory(sCategorySorting );
	String sArDimDirX[] = {T("|left to right|"), T("|right to left|")};
	PropString sDimDirX(6,sArDimDirX, T("|order X-direction|"));			sDimDirX.setCategory(sCategorySorting );
	String sArDimDirY[] = {T("|bottom to top|"), T("|top to bottom|")};
	PropString sDimDirY(7,sArDimDirY, T("|order Y-direction|"));			sDimDirY.setCategory(sCategorySorting );
			
// category range filter
	String sDesc1 = T("|Sets the beginning of a filter range in|");
	String sDesc2X = T("|X-World|");
	String sDesc2Y = T("|Y-World|");
	String sDesc3 = T("|Direction of the viewport|");	
	String sDesc4 = T("|A negative value transforms the range to the opposite side of the element.|");
	String sDesc5 = T("|Sets the end of a filter range in|");
	
		
	String sCategoryRangeFilter = T("|Range Filter|");
	PropDouble dLowerMarginX(2,U(0), T("|X-Start|"));	
	dLowerMarginX.setDescription( sDesc1+" " +sDesc2X + " " +sDesc3 + " " + sDesc4);
	dLowerMarginX.setCategory(sCategoryRangeFilter);
	PropDouble dUpperMarginX(3,U(0), T("|X-End|"));		
	dUpperMarginX.setDescription( sDesc5+" " +sDesc2X);
	dUpperMarginX.setCategory(sCategoryRangeFilter);
	
	
	PropDouble dLowerMarginY(0,U(0),T("|Y-Start|"));
	dLowerMarginY.setDescription( sDesc1+" " +sDesc2Y + " " +sDesc3 + " " + sDesc4);
	dLowerMarginY.setCategory(sCategoryRangeFilter);
	PropDouble dUpperMarginY(1,U(0), T("|Y-End|"));		
	dUpperMarginY.setDescription( sDesc5+" " +sDesc2Y);
	dUpperMarginY.setCategory(sCategoryRangeFilter);

// category property filter	
	String sCategoryExcludePropertyFilter = T("|Exclude Property Filter|");
	PropString sExcludeBeamtype4Pack(17, "",  T("|Beam type|"));	sExcludeBeamtype4Pack.setCategory(sCategoryExcludePropertyFilter );
	sExcludeBeamtype4Pack.setDescription(sPropDesc + " " + T("|See corresponding property to see available Beamtypes|"));	
	PropString sExcludeColor(18,"", +  T("|Color|"));					sExcludeColor.setCategory(sCategoryExcludePropertyFilter );
	PropString sExcludeCode(24, "",   T("|Beamcode|"));				sExcludeCode.setCategory(sCategoryExcludePropertyFilter );
	sExcludeColor.setDescription(sPropDesc );	
	
	String sCategoryIncludePropertyFilter = T("|Include Property Filter|");		
	PropString sBeamtype(16, "",   T("|Beam Type|")+" ");				sBeamtype.setCategory(sCategoryIncludePropertyFilter );
	sBeamtype.setDescription(sPropDesc + " " + T("|See corresponding property to see available Beamtypes|"));
	PropString sIncludeColor(13,"",  T("|Color|")+" ");					sIncludeColor.setCategory(sCategoryIncludePropertyFilter );
	sIncludeColor.setDescription(sPropDesc );	
	PropString sIncludeCode(23, "",   T("|Beamcode|")+" ");				sIncludeCode.setCategory(sCategoryIncludePropertyFilter );
	PropString sIncludeLabel(22, "",   T("|Label|")+" ");					sIncludeLabel.setCategory(sCategoryIncludePropertyFilter );
	
// category display 	
	String sCategoryDisplay = T("|Display|");		
	PropString sDimStyle(0, _DimStyles, T("|Dimstyle|"));				sDimStyle.setCategory(sCategoryDisplay);
	PropString sAutoScaleDimline(19, sArNY,  T("|Autoscale Dimlines|"),1);sAutoScaleDimline.setCategory(sCategoryDisplay);
	PropDouble dScaleFactor(4,1, T("|Autoscale Factor|"),_kNoUnit);	dScaleFactor.setCategory(sCategoryDisplay);
	PropString sDescAlias(4,"",T("|Description Alias|"));					sDescAlias.setCategory(sCategoryDisplay);
	PropInt nColor (0,171,T("|Color|")+"  ");									nColor .setCategory(sCategoryDisplay);

	
	String sNotchTypes[] = {"HSB_EWALLINTERSECTIONSTANDARD", "HSB_EWALLINTERSECTIONSTONEMILLNOTCH","HSB_EWALLINTERSECTIONLOGDOVE", "HSB_EWALLINTERSECTIONDIAGONAL","HSB_EWALLINTERSECTIONSADDLENOTCH"};	
	
	if (_bOnInsert) {
		_Pt0 = getPoint(T("|Insertion point|")); // select point
		Viewport vp = getViewport(T("|Select a viewport|")); // select viewport
  		_Viewport.append(vp);
		nZn.set(vp.activeZoneIndex());
		showDialog(T("|_Default|"));
		return;
	}	


// set the diameter of the 3 circles, shown during dragging
	setMarbleDiameter(U(4));

// ints
	int nShowOpSize = sArShowOpSize.find(sShowOpSize,0);
	int bAutoScale =sArNY.find(sAutoScaleDimline,1);
	int nArReferenceBy[] = {99,-5,-4,-3,-2,-1,0,1,2,3,4,5};
	int n = sArReferenceBy.find(sReferenceBy);
	if(n<0 || n>11) n=0;
	int nReferenceBy =nArReferenceBy[n];
	int nShowOffsetsAngles=sArShowOffsetsAngles.find(sShowOffsetsAngles);
	int nDimDir = sArDimDir.find(sDimDir);
	
// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);
	
// collect a list of upper case beamtypes if requested	
	String sUpperBeamTypes[0];
	if (sBeamtype!= "" || sExcludeBeamtype4Pack!="")
	{
		sUpperBeamTypes = _BeamTypes;
		for (int i = 0; i < sUpperBeamTypes.length(); i++)
			sUpperBeamTypes[i].makeUpper();
	}	

// build arrays for exclusive color
	int nIncludeColors[0]; // collect exclusive colors
	int nBeamtypes[0];
	int nExcludeBeamtype4Pack[0];
	String sList;
	sList = sIncludeColor;
	for (int i = 0; i < 3; i++)
	{
		while (sList.length()>0 || sList.find(";",0)>-1)
		{
			String sToken = sList.token(0);	
			sToken.trimLeft();
			sToken.trimRight();		
			sToken.makeUpper();
			double dToken = sToken.atof();
			int nToken = sToken.atoi();
			if (i==0 && nIncludeColors.find(nToken)<0)					nIncludeColors.append(nToken);
			else if (i==1 && sUpperBeamTypes.find(sToken)>-1)			nBeamtypes.append(sUpperBeamTypes.find(sToken));
			else if (i==2 && sUpperBeamTypes.find(sToken)>-1)			nExcludeBeamtype4Pack.append(sUpperBeamTypes.find(sToken));

			int x = sList.find(";",0);
			sList.delete(0,x+1);
			sList.trimLeft();	
			if (x==-1)
				sList = "";	
		}
		if (i == 0)	sList = sBeamtype;
		else if (i == 1)	sList = sExcludeBeamtype4Pack;		
	}	


	int nExcludeColors[0]; // collect exclusive colors
	sList = sExcludeColor;
	for (int i = 0; i < 3; i++)
	{
		while (sList.length()>0 || sList.find(";",0)>-1)
		{
			String sToken = sList.token(0);	
			sToken.trimLeft();
			sToken.trimRight();		
			sToken.makeUpper();
			int nToken = sToken.atoi();
			nExcludeColors.append(nToken);
			
			int x = sList.find(";",0);
			sList.delete(0,x+1);
			sList.trimLeft();	
			if (x==-1)
				sList = "";	
		}
	}

	String sArExcludeCode[0]; // collect exclusive codes
	sList = sExcludeCode;
	for (int i = 0; i < 3; i++)
	{
		while (sList.length()>0 || sList.find(";",0)>-1)
		{
			String sToken = sList.token(0);	
			sArExcludeCode.append(sToken.trimLeft().trimRight().makeUpper());		
			int x = sList.find(";",0);
			sList.delete(0,x+1);
			sList.trimLeft();	
			if (x==-1)
				sList = "";	
		}
	}
	String sArIncludeCode[0]; // collect exclusive codes
	sList = sIncludeCode;
	for (int i = 0; i < 3; i++)
	{
		while (sList.length()>0 || sList.find(";",0)>-1)
		{
			String sToken = sList.token(0);	
			sArIncludeCode.append(sToken.trimLeft().trimRight().makeUpper());		
			int x = sList.find(";",0);
			sList.delete(0,x+1);
			sList.trimLeft();	
			if (x==-1)
				sList = "";	
		}
	}


	String sTslNames[0]; // collect exclusive codes
	sList = sTSLName;
	for (int i = 0; i < 3; i++)
	{
		while (sList.length()>0 || sList.find(";",0)>-1)
		{
			String sToken = sList.token(0);	
			sTslNames.append(sToken.trimLeft().trimRight().makeUpper());		
			int x = sList.find(";",0);
			sList.delete(0,x+1);
			sList.trimLeft();	
			if (x==-1)
				sList = "";	
		}
	}

// do something for the last appended viewport only
	if (_Viewport.length()==0) return; // _Viewport array has some elements
	Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
	_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
	if (!vp.element().bIsValid()) return;

	CoordSys ms2ps = vp.coordSys();
	CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
	Element el = vp.element();	
	PLine plEnvelope = el.plEnvelope();
	setDependencyOnEntity(el);

	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	ptOrg = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

vx.vis(_Pt0,1);

// modelspace vars
	Point3d pt0ms = _Pt0;
	pt0ms.transformBy(ps2ms);

// order vectors
	Vector3d vecX = _XW;
	vecX.transformBy(ps2ms);vecX.normalize();
	vecX.normalize();	
	Vector3d vecY= _YW;
	vecY.transformBy(ps2ms);	vecY.normalize();
	vecY.normalize();
	Vector3d vecZ = vecX.crossProduct(vecY);

	pt0ms.vis(3);
	
// some ints
	int nDimDirX = 1;
	if (sArDimDirX[1] == sDimDirX)
			nDimDirX = -1;
	int nDimDirY = 1;
	if (sArDimDirY[1] == sDimDirY)
			nDimDirY = -1;

	int nDimObj = sArDimObj.find(sDimObj);
	int nDimType = nArDimType[sArDimType.find(sDimType)];
			
	int nDispDelta = _kDimNone, nDispChain = _kDimNone , nDispExtremes = _kDimNone;
	
	if (sDisplayModeDelta == sArDisplayMode[0])	
		nDispDelta = _kDimPar;
	else if (sDisplayModeDelta == sArDisplayMode[1])	
		nDispDelta = _kDimPerp;
		
	if (sDisplayModeChain == sArDisplayMode[0])	
		nDispChain = _kDimPar;
	else if (sDisplayModeChain == sArDisplayMode[1])	
		nDispChain = _kDimPerp;	

	if (nDisplayModeExtremes==0 || nDisplayModeExtremes==3)	
		nDispExtremes = _kDimPar;
	else if (nDisplayModeExtremes==1 || nDisplayModeExtremes==4)
		nDispExtremes = _kDimPerp;	

		
// Display
	Display dp(nColor);
	double dScale = ps2ms.scale()*dScaleFactor;
	if (bAutoScale)
		dp.dimStyle(sDimStyle,dScale);	
 	else
		dp.dimStyle(sDimStyle);	
		
// collect objects
	Beam bm[0], bmDimX[0], bmDimY[0], bmDimS[0],bmThisZone[0];
	GenBeam gb[0], gbAll[0], gbThisZone[0], gbsRef[0];;
	Opening op[0];
	OpeningRoof opRoof[0];
	PlaneProfile ppElement(plEnvelope), ppFrame;
	EntityCollection ecBeamPacks[0];
	Element elRooms[0];
	
	gbAll = el.genBeam();
	Body bdGbAll[0];
	Body bodiesThis[0];
	Body bodiesRef[0];	

// remove any dummy and any excluded or invalid code 
	for (int i=gbAll.length()-1;i>=0;i--)
	{
		GenBeam gb = gbAll[i];
		int bIsDummy = gb.bIsDummy();
		String sCode = gb.name("beamcode").token(0);
	// do not consider any dummy	// code inclusion/exclusion
		if (bIsDummy  || (sArExcludeCode.length()>0 && sArExcludeCode.find(sCode)>-1) ||
							  (sArIncludeCode.length()>0 && sArIncludeCode.find(sCode)<0))
		{
			gbAll.removeAt(i);
			continue;	
		}
						
	}	
		
// append all beams of zone 0 to a standard array
	Body bdCombine;
	for (int i=0;i<gbAll.length();i++)
	{
		GenBeam gb = gbAll[i];
		int nMyZone = gbAll[i].myZoneIndex();
		int bIsBeam = gbAll[i].bIsKindOf(Beam());
		Body bd = gbAll[i].envelopeBody(false,true);
		
		bdGbAll.append(bd); // collect bodies of all genbeams
		if (bIsBeam  && nMyZone  == 0)
		{
			bm.append((Beam)gbAll[i]);
			bdCombine.combine(bd);	
		}
		if (nMyZone == nZn)
		{
			//bd.vis(40);
			bodiesThis.append(bd);
			gbThisZone.append(gb);	
			if (bIsBeam)	bmThisZone.append((Beam)gb);	
		}		
		if (nMyZone == nReferenceBy)
		{
			//bd.vis(40);
			bodiesRef.append(bd);
			gbsRef.append(gb);		
		}
	}
	ppFrame= bdCombine.shadowProfile(Plane(ptOrg,vz));
	//ppFrame.vis(6);		


// Beams
	if ((nDimObj == 0 || nDimObj == 3) && nBeamtypes.length() < 1) 
	{
		Beam bmTmp[0];
		
	// loop twice for x and y
		Vector3d vecFilter = vecX;
		bmTmp=bmThisZone;	
		for(int xy=0;xy<2;xy++)
		{
			// collect beams for dim, if zone != collect all beams
			if (nZn == 0)
				bmTmp = vecFilter.filterBeamsPerpendicularSort(bmTmp);
			// exclude beams with color
			for (int i = 0; i < bmTmp.length(); i++)
			{
				int n = bmTmp[i].myZoneIndex();
				if (n!=nZn)continue;
				int c = bmTmp[i].color();
				int exclude = nExcludeColors.find(c);
				int exclusive = nIncludeColors.find(c);
				
				// exclude color/exclusive color
				if ((exclude <0 && n == nZn && sIncludeColor == "") || (n == nZn &&  exclusive >-1))
				{
					if (xy==0)
					{
						bmDimY.append(bmTmp[i]);
						//bmTmp[i].envelopeBody().vis(1);
					}
					else
					{
						bmDimX.append(bmTmp[i]);
						//bmTmp[i].envelopeBody().vis(3);
					}
				}				
			}
			bmTmp=bmThisZone;
			vecFilter=vecY;
		}// next xy
	}
// Genbeams: Sheets and Sips
	else if (nDimObj == 1)
	{ 
		String sInclude = sIncludeLabel.makeUpper();
		GenBeam gbAux[] = el.genBeam(nZn);
		for (int i = 0; i < gbAux.length(); i++)
		{	
			// only sheets and sips
			if (!gbAux[i].bIsKindOf(Sheet()) && !gbAux[i].bIsKindOf(Sip()))continue;
		
		// skip other labels if selected		
			if (sInclude !="" && gbAux[i].label().makeUpper()!=sInclude)continue;
			// exclude color
			if (nExcludeColors.find(gbAux[i].color())<0 && gbAux[i].myZoneIndex() == nZn && sIncludeColor == "")
				gb.append(gbAux[i]);
			// exclusive color
			else if(gbAux[i].myZoneIndex() == nZn &&  nIncludeColors.find(gbAux[i].color())>-1)
				gb.append(gbAux[i]);		
		}	
			
		
	}
	// openings
	else if (nDimObj == 4){ 
		op.append(el.opening());
		
		// get all roof openings of the parent group
		if (el.bIsKindOf(ElementRoof()))
		{
			Group grEl = el.elementGroup();
			Group grFloor(grEl.namePart(0) +"\\" + grEl.namePart(1));
			Entity entOp[] = grFloor.collectEntities(true,OpeningRoof(),_kModelSpace);

			// filter those which intersect with the element: assuming that the average point is inside the element contour
			for(int i=0;i<entOp.length();i++)
			{
				OpeningRoof opr = (OpeningRoof)entOp[i];
				ppElement.subtractProfile(PlaneProfile(opr.plShape()));	
				Point3d pt[]=opr.plShape().vertexPoints(true);
				Point3d ptAverage;
				ptAverage.setToAverage(pt);
				if (PlaneProfile(plEnvelope).pointInProfile(ptAverage)!=_kPointOutsideProfile)
				{
					opRoof.append(opr);
					PLine pl = opr.plShape();
					pl.transformBy(ms2ps);
					Display dpOp(171);
					dpOp.draw(pl);	
				}
			}
			
		}
		//opRoof.append(el.)
	}

	// beam packs
	else if (nDimObj == 5){ 
		Beam bmTmp[0];
		bmTmp = vx.filterBeamsPerpendicularSort(bm);		
		
		Beam arBmToPack[0];
		String arStrDiffer[0];		
	
		for (int b=0; b<bmTmp.length(); b++) 
		{
			
			arBmToPack.append(bmTmp[b]);
			if (nExcludeBeamtype4Pack.find(bmTmp[b].type())>-1)
				arStrDiffer.append(el.number()+"_"+bmTmp[b].type());
			else
				arStrDiffer.append(el.number());
		}		
		ecBeamPacks = Beam().composeBeamPacks(arBmToPack,arStrDiffer);
	}	
	// rooms and load bearing points
	else if (nDimObj == 6 || nDimObj == 7){ 
		// collect stickframe elements below if it is a roof element
		if (el.bIsKindOf(ElementRoof()))
		{
		// the ref point from the zone
			Point3d ptRef = el.zone(nZn).ptOrg();
			ptRef.vis(2);
		
		// find all wall elements interfering
			Group grElements [] = Group().allElementGroups();
			Element elSF[0];
			for (int e=0;e<grElements .length();e++)
			{
			// ignore block groups
				if (grElements[e].name().find("_BLOCK_",0)>-1)
				{
					continue;
				}						

				Element elGr = grElements[e].elementLinked();
				if (!elGr.bIsKindOf(ElementWall())) continue;
				
				//test if the linked wall element intersects the contour of the floor element
				PlaneProfile ppFloor(plEnvelope);
				ppFloor.intersectWith(PlaneProfile(elGr.plOutlineWall()));
				
				if (ppFloor.area()>pow(dEps,2))
				{
					//elGr.plOutlineWall().vis(e);
					ppFloor.vis(4);
					
					LineSeg ls = PlaneProfile(elGr.plEnvelope()).extentInDir(elGr.vecX());
					Point3d pt[0];
					pt.append(ls.ptStart());
					pt.append(ls.ptEnd());
					pt = Line(ptOrg,elGr.vecY()).orderPoints(pt);
					double dDistBottom, dDistTop;
					dDistBottom = elGr.vecY().dotProduct(pt[0]-ptRef);
					dDistTop = elGr.vecY().dotProduct(pt[1]-ptRef);
					if (dDistBottom < 0 && dDistTop>-U(10)) //&& 
						//elGr.vecX().isParallelTo(vy))//+el.dBeamWidth()
						elSF.append(elGr);
				}
			}
			elRooms = elSF;		
		}
		else if (el.bIsKindOf(ElementWall()))
		{
			ElementWall elWall = (ElementWall) el;
			elRooms.append(elWall.getConnectedElements());		
		}
		
	}	
	// collect beam by beamtype
	if (nBeamtypes.length() > 0)
	{
		if (nBeamtypes.find(6) > -1)
			nBeamtypes.append(27);
		
		Beam bmTmp[0], bmTmp2[0];
		// cache all requested beamtypes
		for (int i = 0; i < bm.length(); i++)
		{
			if (nBeamtypes.find(bm[i].type())>-1)
				bmTmp2.append(bm[i]);	
		}
				
		bmTmp = vecX.filterBeamsPerpendicularSort(bmTmp2);
		for (int i = 0; i < bmTmp.length(); i++)
			// exclude color
			if (nExcludeColors.find(bmTmp[i].color())<0 && bmTmp[i].myZoneIndex() == nZn && sIncludeColor == "")
				bmDimY.append(bmTmp[i]);
			// exclusive color
			else if(bmTmp[i].myZoneIndex() == nZn &&  nIncludeColors.find(bmTmp[i].color())>-1)
				bmDimY.append(bmTmp[i]);			
		bmTmp = vecY.filterBeamsPerpendicularSort(bmTmp2);
		for (int i = 0; i < bmTmp.length(); i++)
			// exclude color
			if (nExcludeColors.find(bmTmp[i].color())<0 && bmTmp[i].myZoneIndex() == nZn && sIncludeColor == "")
				bmDimX.append(bmTmp[i]);
			// exclusive color
			else if(bmTmp[i].myZoneIndex() == nZn &&  nIncludeColors.find(bmTmp[i].color())>-1)
				bmDimX.append(bmTmp[i]);			
	}		


// get envelope dimensions
	LineSeg segElement = ppElement.extentInDir(vx);
	double dXElement = abs(vecX.dotProduct(segElement.ptStart()-segElement.ptEnd()));
	double dYElement = abs(vecY.dotProduct(segElement.ptStart()-segElement.ptEnd()));
	Point3d ptSegMid=segElement.ptMid();
	//segElement.vis(63);

// declare margin bodies
	Body bdMarginX, bdMarginY;
	double dXMargin = abs(dUpperMarginX - dLowerMarginX);
	if (dXMargin >0 && abs(dUpperMarginX - dLowerMarginX ))
	{
	// default reference from origin
		int nDir =-1;
	// if lower margin <0 take the reference from opposite side
		if (dLowerMarginX<0)nDir*=-1;	

	// to catch points outside of the element contour extent margin if it starts from 0
		int nXFlag = 1;
		if(dLowerMarginX==0)
		{
			dXMargin *=2;
			nXFlag =0;		
		}
				
		Point3d pt = ptSegMid+vecX*(nDir*.5*dXElement+dLowerMarginX);pt.vis(5);
		bdMarginX = Body(pt,vecX,vecY,vecZ, dXMargin,U(30000), U(2000),nXFlag ,0,0);
		bdMarginX.vis(1);
		
		if (_bOnDebug){Body bd = bdMarginX;bd.transformBy(ms2ps);bd.vis(1);}
	}	

	double dYMargin = abs(dUpperMarginY - dLowerMarginY);
	if (dYMargin>0 && abs(dUpperMarginY - dLowerMarginY)>0)
	{
	// default reference from origin
		int nDir =-1;
	// if lower margin <0 take the reference from opposite side
		if (dLowerMarginY<0)nDir*=-1;		
		
	// to catch points outside of the element contour extent margin if it starts from 0
		int nYFlag = 1;
		if(dLowerMarginY==0)
		{
			dYMargin *=2;
			nYFlag=0;		
		}	
		
		Point3d pt = ptSegMid+vecY*(nDir*.5*dYElement+dLowerMarginY);pt.vis(5);	
		bdMarginY = Body(pt,vecX,vecY,vecZ, U(30000),dYMargin , U(2000),0,nYFlag ,0);
		bdMarginY.vis(2);
		
		if (_bOnDebug){Body bd = bdMarginY ;bd.transformBy(ms2ps);bd.vis(2);}
	}	


// collect reference
	Point3d ptRefX[0], ptRefY[0];	
	
// collect element reference if 'rooms' are selected
	if (nDimObj == 6) 
	{
		Point3d pt[] = plEnvelope.vertexPoints(true);
		pt = Line(el.ptOrg(),el.vecY()).orderPoints(pt);
		if (pt.length()>0)
		{
			ptRefX.append(pt[0]);	
			ptRefX.append(pt[pt.length()-1]);		
		}
		pt = Line(el.ptOrg(),el.vecX()).orderPoints(pt);
		if (pt.length()>0)
		{
			ptRefY.append(pt[0]);	
			ptRefY.append(pt[pt.length()-1]);		
		}
	}
// element roof reference
	else if (el.bIsKindOf(ElementRoof()) && nReferenceBy==99)
	{
		ElementRoof elRoof = (ElementRoof )el;
		Body bdEl(plEnvelope,vz*elRoof.dReferenceHeight(),1);
		//bdEl.vis(5);
		
		Point3d pt1,pt2;
		pt1 = ptOrg;	
		double dX = bdEl.lengthInDirection(vx), dY=bdEl.lengthInDirection(vy), dZ=bdEl.lengthInDirection(vz);	
		pt2 = pt1+vx*dX+vy*dY-vz*dZ;	
		
		bdEl.transformBy(ms2ps);
		bdEl.vis(5);		

		ptRefX.append(pt1);
		ptRefX.append(pt2);		

		ptRefY.append(pt1);
		ptRefY.append(pt2);	


		pt1.transformBy(ms2ps);
		pt2.transformBy(ms2ps);

		pt1.vis(70);	
		pt2.vis(70);
	}
// element wall reference
	else if (el.bIsKindOf(ElementWall()) && nReferenceBy==99)
	{
	// get the grip points of the profile
		PlaneProfile profMod(el.plOutlineWall());
		LineSeg ls = profMod.extentInDir(vx);
		Point3d ptMid = ls.ptMid();
		
	// get the offsets
		int n = 1;
		for (int j=0;j<2;j++)
		{
			double dMove;
			for (int i=1;i<6;i++)
				dMove = dMove+el.zone(i*n).dH();	
				
			if (j==0)
				dMove = el.dPosZOutlineFront()-dMove;
			else
				dMove =el.dPosZOutlineBack()+el.dBeamWidth()+dMove;
		
		
		// modify the contour
			Point3d pnts[0];
			pnts = profMod.getGripEdgeMidPoints(); // get all the mid edge grip points	
			
		// determine which point is closest to the ref
			Point3d ptRef = ptMid+n*vz*.5*abs(vz.dotProduct(ls.ptStart()-ls.ptEnd()));
			ptRef.vis(3);		
		
			int nInd = -1;
			double dDistMin = 0;
			for (int p=0; p<pnts.length(); p++)
			{
				Point3d pt = pnts[p];
				//pt.vis();
				double dDist = Vector3d(ptRef-pt).length();
				if (p==0 || dDist<dDistMin) 
				{
					dDistMin = dDist;
					nInd = p;
				}
			}
			
			// move a grip point with a vector towards _PtG[0]
			if (nInd>=0 && abs(dMove)>dEps)
				profMod.moveGripEdgeMidPointAt(nInd, ptRef-pnts[nInd]-vz*dMove);
			
			n*=-1;
		}// next j	
		//profMod.transformBy(ms2ps);
		profMod.vis(2);
		
	// collect the vertices
		PLine pl[]=profMod.allRings();
		Point3d pt[0];
		for (int i=0;i<pl.length();i++)
			pt.append(pl[i].vertexPoints(true)); 

	// orderX
		pt = Line(_Pt0,vecX).orderPoints(pt);
		if (pt.length()>0)
		{
			ptRefX.append(pt[0]);
			ptRefX.append(pt[pt.length()-1]);	
		}	
	// orderY
		pt = Line(_Pt0,vecY).orderPoints(pt);
		if (pt.length()>0)
		{
			ptRefY.append(pt[0]);
			ptRefY.append(pt[pt.length()-1]);	
		}		


	}	
// zone reference
	else
	{	
		String sInclude = sIncludeLabel.makeUpper();
		for (int i = 0; i < gbsRef.length(); i++)
		{	
			GenBeam gb = gbsRef[i];
			String sLabel = gb.label().makeUpper();
		// skip other labels if selected	
			if (sInclude !="" && sLabel!=sInclude)continue;

		// if no exclude color is defined or the exclude color does not match the genbeam color and the zone index matches the referenz zone add it			
			if ((nExcludeColors.length()<1 || nExcludeColors.find(gb.color())<0))
			{
				//bodiesRef[i].vis(i);
				ptRefX.append(bodiesRef[i].extremeVertices(vecX));
				ptRefY.append(bodiesRef[i].extremeVertices(vecY));			
			}
		}
	}

	ptRefX = Line(pt0ms,nDimDirX * vecX).orderPoints(ptRefX);	
	if (ptRefX.length()>2){ptRefX.swap(1,ptRefX.length()-1); ptRefX.setLength(2);}
	ptRefY = Line(pt0ms,nDimDirY * vecY).orderPoints(ptRefY);
	if (ptRefY.length()>2){ptRefY.swap(1,ptRefY.length()-1); ptRefY.setLength(2);}	

//vis refpoints in debug
	if (_bOnDebug){
		Point3d ptRefDebug[0];
		ptRefDebug = ptRefX;
		for (int i = 0; i < ptRefDebug.length(); i++){
			ptRefDebug[i].transformBy(ms2ps);
			ptRefDebug[i].vis(3);
		}
		//ptRefDebug[0].vis(5);
		//ptRefDebug[ptRefDebug.length()-1].vis(5);
	}
		
		
// declare dimline
	Point3d ptDimX[0], ptDimY[0];	
	DimLine dlX(_Pt0, _XW, _YW);
	DimLine dlY(_Pt0, _YW, -_XW);
		
//store in global arrays
	Point3d ptBmX[0], ptBmY[0], ptGbX[0], ptGbY[0],ptElX[0], ptElY[0],ptOpX[0], ptOpY[0], ptLogX[0], ptLogY[0], ptRoomsX[0], ptRoomsY[0];
	if (nDimObj==0)
	{
	if (nDimType == _kCenter){ // center
		dlX.transformBy(ps2ms);
		dlY.transformBy(ps2ms);
		ptBmX.append(dlX.collectDimPoints(bmDimX, nDimType));	
		ptBmY.append(dlY.collectDimPoints(bmDimY, nDimType));
		dlX.transformBy(ms2ps);
		dlY.transformBy(ms2ps);
		
		for (int i = 0; i < bm.length(); i++)
		{
		if (nExcludeColors.find(bm[i].color())<0 && nDimObj == 3){		
			// notch dim
			Entity ents[0];
			ents = bm[i].eToolsConnected();
			for (int j = 0; j< ents.length(); j++)
			{
				//find all the entitys that have a tool asigned
				String st = ents[j].typeDxfName();
				if (sNotchTypes.find(ents[j].typeDxfName())>-1)
				{
					//Find the Midle point of the cut
					if (ents[j].bIsKindOf(ToolEnt()))
					{
						ToolEnt tEnt = (ToolEnt) ents[j];
						//Find the Midle point of the cut
						Point3d ptGrip = tEnt.ptOrg();
						if (ptGrip.length()>0)
							ptBmX.append(ptGrip);
					}
				}					
			}				
		}}		
	}
	else if (nDimType !=4 && nDimType !=0){//left, right, both
		// reasign for log element dim
		if (nDimObj == 3)
			bmDimX = bm;
			
		int bHasXMargin = bdMarginX.volume()>pow(dEps,3);
		int bHasYMargin = bdMarginY.volume()>pow(dEps,3);
		
		Beam bmDim[0];
		bmDim = bmDimX;
		
		bdMarginX.vis(6);	
		for (int i = 0; i < bmDim.length(); i++)
		{
		// beam dim
			Body bdDim;
			int n= gbAll.find(bmDim[i]);
			bdDim = bdGbAll[n];
			
			int bAddDim = TRUE;
		// calculate intersecting body of beam and margin
			if (dUpperMarginX != 0 || dLowerMarginX != 0)
				bAddDim = bdDim.hasIntersection(bdMarginX);		
			if (bAddDim )
			{
				bdDim.vis(1);
				vecX.vis(bdDim.ptCen(),1);
				if (_bOnDebug){Body bd = bdDim;bd.transformBy(ms2ps);bd.vis(94);}
				Point3d ptDim[0];
				ptDim = bdDim.extremeVertices(vecY);//
				if (nDimType == _kLeft && ptDim.length() > 0)
					ptBmY.append(ptDim[0]);
				else if (nDimType == _kRight && ptDim.length() > 1)
					ptBmY.append(ptDim[1]);
				else
					ptBmY.append(ptDim);		
			}	
			else
				bdDim.vis(94);
			//bdDim.vis(1);
		}
	// debug
		for (int x=0;x<ptBmY.length();x++){
			Point3d pt = ptBmY[x];pt.vis(40);	pt.transformBy(ps2ms);pt.vis(30);
				}	
			
		bmDim = bmDimY;
		for (int i = 0; i < bmDim.length(); i++){
			Body bdDim;
			int n= gbAll.find(bmDim[i]);
			bdDim = bdGbAll[n];
			int bAddDim = true;
		// calculate intersecting body of beam and margin
			if (dUpperMarginY != 0 || dLowerMarginY!= 0)  
				bAddDim = bdDim.hasIntersection(bdMarginY);		
			if (bAddDim)
			{
				bdDim.vis(3);
				Point3d ptDim[0];
				ptDim = bdDim.extremeVertices(vecX);
				vecY.vis(bdDim.ptCen(),i);
				if (nDimType == _kLeft && ptDim.length() > 0)
					ptBmX.append(ptDim[0]);
				else if (nDimType == _kRight && ptDim.length() > 1)
					ptBmX.append(ptDim[1]);
				else
					ptBmX.append(ptDim);
			}
			else
				bdDim.vis(8);			
			//bdDim.vis(2);
		}	
		
		for (int x=0;x<ptBmX.length();x++)
		{	
			Point3d pt = ptBmX[x];	
			//pt.transformBy(ps2ms);
			pt.vis(30);
		}

	// fall back to hull if no y dimpoints were collected (i.e. for rhomb shaped elements)
		if (ptBmY.length()<1 && ptRefY.length()>0)
		{
			PLine plHull(vz);
			plHull.createConvexHull(Plane(ptOrg,vz),ptRefY);
			
			PlaneProfile pp(plHull);
			pp.shrink(-U(10));
			pp.shrink(U(20));
			pp.shrink(-U(10));
			PLine plRings[] =pp.allRings();
			if(plRings.length()>0)
				ptBmY.append(plRings[0].vertexPoints(true));	
			pp.transformBy(ms2ps);	
			pp.vis(4);	
			
		}
		
	}
	else//All
	{
		if (nDimObj == 3)// logelement
		{			
			for (int i = 0; i < bm.length(); i++)
			{
			if (nExcludeColors.find(bm[i].color())<0){
				// beam dimensions
				Body bdDim;
				int n= gbAll.find(bm[i]);
				bdDim = bdGbAll[n];	
				int nDim = TRUE;
				// calculate intersecting body of beam and margin
				if (dUpperMarginY != 0 || dLowerMarginY != 0)
					nDim = bdDim.intersectWith(bdMarginX);		
				if (nDim){
					Point3d ptDim[0];
					ptDim = bdDim.extremeVertices(vx);
					if (nDimType == _kLeft && ptDim.length() > 0)
						ptBmX.append(ptDim[0]);
					else if (nDimType == _kRight && ptDim.length() > 1)
						ptBmX.append(ptDim[1]);
					else
						ptBmX.append(ptDim);
				}
			}}
		}	
		else
		{
			// for beams collect left and right
			ptBmX.append(dlX.collectDimPoints(bmDimX, _kLeftAndRight));	
			ptBmY.append(dlY.collectDimPoints(bmDimY, _kLeftAndRight));	
		}		
	}
	}// END IF (nDimObj==0)


//collect genbeams: sheets and sips
	else if(nDimObj == 1)// version 1.74
	{
		if (nDimType == _kCenter){ // center
			dlX.transformBy(ps2ms);
			dlY.transformBy(ps2ms);
			ptGbX.append(dlX.collectDimPoints(gb, nDimType));	
			ptGbY.append(dlY.collectDimPoints(gb, nDimType));
			dlX.transformBy(ms2ps);
			dlY.transformBy(ms2ps);
		}
		else if (nDimType != 4){//left, right, both
		
			Vector3d vDir = _XW;
			vDir.transformBy(ps2ms);	
			for (int i = 0; i < gb.length(); i++){
				Body bdDim;
				int n= gbAll.find(gb[i]);
				bdDim = bdGbAll[n];		
				bdDim.vis(1);
				int nDim = TRUE;
				// calculate intersecting body of beam and margin
				if (dUpperMarginY != 0 || dLowerMarginY != 0)
					nDim = bdDim.intersectWith(bdMarginX);		
				if (nDim){
					Point3d ptDim[0];
					ptDim = bdDim.extremeVertices(vDir);
					if (nDimType == _kLeft && ptDim.length() > 0)
						ptGbX.append(ptDim[0]);
					else if (nDimType == _kRight && ptDim.length() > 1)
						ptGbX.append(ptDim[1]);
					else
						ptGbX.append(ptDim);
					for (int p= 0; p< ptDim.length(); p++)
						ptDim[p].vis(5);	
				}					
			}
			
			vDir = _YW;
			vDir.transformBy(ps2ms);
			for (int i = 0; i < gb.length(); i++){
				Body bdDim;
				int n= gbAll.find(gb[i]);
				bdDim = bdGbAll[i];	
				//bdDim.vis(1);
				int nDim = TRUE;
				// calculate intersecting body of beam and margin
				if (dUpperMarginX != 0 || dLowerMarginX != 0)
					nDim = bdDim.intersectWith(bdMarginY);		
				if (nDim){
					Point3d ptDim[0];
					ptDim = bdDim.extremeVertices(vDir);
					if (nDimType == _kLeft && ptDim.length() > 0)
						ptGbY.append(ptDim[0]);
					else if (nDimType == _kRight && ptDim.length() > 1)
						ptGbY.append(ptDim[1]);
					else
						ptGbY.append(ptDim);
					for (int p= 0; p< ptDim.length(); p++)
						;//ptDim[p].vis(5);		
				}
			}			
		}
		else//All	// version 1.79
		{
			Vector3d vecX =_XW;
			Vector3d vecY =_YW;
			vecX .transformBy(ps2ms);
			vecY .transformBy(ps2ms);
			for (int i = 0; i < gb.length(); i++)
			{
				PLine plines[0];	
				// get contours from type
				if (gb[i].bIsKindOf(Sheet()))
				{
					Sheet g = (Sheet)gb[i];
					plines.append(g.plOpenings());
					plines.append(g.plEnvelope());
				}
				else if (gb[i].bIsKindOf(Sip()))
				{
					Sip g = (Sip)gb[i];
					plines.append(g.plOpenings());
					plines.append(g.plEnvelope());
				}
					
			// collect all points
				Point3d pts[0];
				for (int r = 0; r < plines.length(); r++)
					pts.append(plines[r].vertexPoints(TRUE));	

			// order and project
				ptGbX.append(Line(_Pt0, vecX).orderPoints(pts));
				ptGbY.append(Line(_Pt0, vecX).orderPoints(pts));
			}				
		}	
	}// END if(nDimObj == 1)  // version 1.74


	// collect element data
	if (sShowConnectingElements == sArNY[1] && nDimType != _kCenter)
	{
		Group gr = el.elementGroup();	
		Group grPar = gr.namePart(0) + "\\" + gr.namePart(1);
		Entity ents[0];
		PLine plOl = el.plOutlineWall();
		plOl.vis(3);
		ents = grPar.collectEntities(FALSE,ElementLog(), _kModelSpace);
		// cast to el
		for (int i = 0; i < ents.length(); i++)
		{
			Element elTmp = (Element)ents[i];
			if (el != elTmp)
			{
				PLine plOlTmp = elTmp.plOutlineWall();
				CoordSys cs;
				cs.setToAlignCoordSys(elTmp.ptOrg(), elTmp.vecX(),elTmp.vecY(),elTmp.vecZ(),elTmp.ptOrg(), elTmp.vecX() * (1+U(1)),elTmp.vecY(),elTmp.vecZ());
				plOlTmp.transformBy(cs);
				plOlTmp.transformBy(-elTmp.vecX() * U(1));
				//plOlTmp.vis(i);
				PlaneProfile pp(plOlTmp);
				PLine plPPOlTmp[]= pp.allRings();
				if (plPPOlTmp.length() > 0)
				{ 
					//plPPOlTmp[0].vis(i);
					PlaneProfile ppEl(plOl);
					ppEl.intersectWith(pp);
					//ppEl.vis(i);
					LineSeg ls = ppEl.extentInDir(vx);
					ptElX.append(ls.ptStart());
					ptElX.append(ls.ptEnd());					
				}
			}	
		}
	}
	
	
// collect opening data
	for (int i = 0; i < op.length(); i++)
	{
		Point3d ptOp[] = op[i].plShape().vertexPoints(TRUE);
		
		if (ptOp.length() > 1)
		{
			
			ptOp = Line(ptOrg,nDimDirX * vecX).orderPoints(ptOp);	
			if (nDimType == 0)// center
				ptOpX.append((ptOp[0]+ptOp[ptOp.length()-1])/2);	
			else// l+r
			{
				ptOpX.append(ptOp[0]);
				ptOpX.append(ptOp[ptOp.length()-1]);
			}
			
			ptOp = Line(ptOrg,nDimDirY * vecY).orderPoints(ptOp);	
			if (nDimType == 0)// center
				ptOpY.append((ptOp[0]+ptOp[ptOp.length()-1])/2);	
			else// l+r
			{
				ptOpY.append(ptOp[0]);
				ptOpY.append(ptOp[ptOp.length()-1]);
			}			
		}	
		
	} 	

// collect opening roof data
	for (int i = 0; i < opRoof.length(); i++)
	{
		Point3d ptOp[0] ;					
		PLine plRings[] = ppElement.allRings();
		int bIsOp[] = ppElement.ringIsOpening();
		for (int i = 0; i <plRings.length(); i++)
			if (bIsOp[i])
				ptOp.append(plRings[i].vertexPoints(TRUE));
		
		// the alignment in layout could vary. pts need to be ordered by a vetror which is transformed to MS
		for (int i = 0; i <plRings.length(); i++)
		if (ptOp.length() > 1)
		{
			// order points in view X direction
			ptOp = Line(ptOrg,nDimDirX * vecX).orderPoints(ptOp);	
			if (nDimType == 0)// center
				ptOpX.append((ptOp[0]+ptOp[ptOp.length()-1])/2);	
			else// l+r
			{
				ptOpX.append(ptOp[0]);
				ptOpX.append(ptOp[ptOp.length()-1]);
			}
			
			// order points in view Y direction
			ptOp = Line(ptOrg,nDimDirY * vecY).orderPoints(ptOp);	
			if (nDimType == 0)// center
				ptOpY.append((ptOp[0]+ptOp[ptOp.length()-1])/2);	
			else// l+r
			{
				ptOpY.append(ptOp[0]);
				ptOpY.append(ptOp[ptOp.length()-1]);
			}		
		}	
		
	} 	

// flag dim to be drawn
	int bDrawDim = FALSE;
		
// collect beam pack data
	for (int i = 0; i <ecBeamPacks.length(); i++)
	{
		// beam packs will only be collected for vertical beams
		EntityCollection ecBeamPack = ecBeamPacks[i];
		Beam bmTmp[] = ecBeamPack.beam();
		
		int nBmType = bmTmp[0].type();
		
		DimLine dlPack(ptOrg, vx,vy);
		Point3d ptPack[0];
		
		// take only packs which are not in the exclusion list
		int bValid = true;
		for (int b = 0; b <bmTmp.length(); b++)
			if (nExcludeBeamtype4Pack.find(bmTmp[b].type())>-1)
				bValid = false;
		if (bValid)
			ptPack = dlPack.collectDimPoints(bmTmp,_kLeftAndRight);
		ptPack = Line(ptOrg,vecX).orderPoints(ptPack);
		
		if (nDimType == _kCenter && ptPack.length()>0)
			ptBmX.append((ptPack[0]+ptPack[ptPack.length()-1])/2);
		else if (nDimType == _kLeft && ptPack.length()>0)
			ptBmX.append(ptPack[0]);		
		else if (nDimType == _kRight && ptPack.length()>0)
			ptBmX.append(ptPack[ptPack.length()-1]);
		// kLeftAndRight and all	
		else if (ptPack.length()>0)
		{
			ptBmX.append(ptPack[0]);
			ptBmX.append(ptPack[ptPack.length()-1]);
			ptBmX.append((ptPack[0]+ptPack[ptPack.length()-1])/2);
		}
		if (ptBmX.length() > 0)
			bDrawDim  = TRUE;
			
	}		
	
// collect room elements ( mode 6 and 7)
	for (int i=0;i<elRooms.length();i++)
	{
		Vector3d  vxRoom = elRooms[i].vecX();
		//vxRoom.transformBy(ms2ps);
		vxRoom.normalize();
		if (vxRoom.isPerpendicularTo(el.vecY()) && (nDimDir == 0 || nDimDir==2))//vx
		{
			vxRoom.vis(elRooms[i].ptOrg(),1);
			el.vecY().vis(elRooms[i].ptOrg(),1);
			Point3d pt[0];
			pt.append(elRooms[i].ptOrg() + elRooms[i].vecZ() * elRooms[i].dPosZOutlineFront());
			pt.append(elRooms[i].ptOrg() + elRooms[i].vecZ() * elRooms[i].dPosZOutlineBack());
			//Vector3d vxMs = vx;
			//vxMs.transformBy(ps2ms);
			pt = Line(el.ptOrg(),el.vecY()).orderPoints(pt);
			//pt[0].vis(6);
			//pt[1].vis(6);
			
			if (nDimType == _kCenter)
				ptRoomsX.append((pt[0]+pt[1])/2);						
			else if (nDimType == _kLeft)
				ptRoomsX.append(pt[0]);	
			else if (nDimType == _kRight)
				ptRoomsX.append(pt[1]);	
			else
			{
				ptRoomsX.append(pt[0]);	
				ptRoomsX.append(pt[1]);					
			}												
		}		
		else if (vxRoom.isPerpendicularTo(el.vecX()) && nDimDir>0)//vy
		{
			Point3d pt[0];
			pt.append(elRooms[i].ptOrg() + elRooms[i].vecZ() * elRooms[i].dPosZOutlineFront());
			pt.append(elRooms[i].ptOrg() + elRooms[i].vecZ() * elRooms[i].dPosZOutlineBack());
			//Vector3d vxMs = vx;
			//vxMs.transformBy(ps2ms);
			pt = Line(el.ptOrg(),el.vecX()).orderPoints(pt);
			
			if (nDimType == _kCenter)
				ptRoomsY.append((pt[0]+pt[1])/2);						
			else if (nDimType == _kLeft)
				ptRoomsY.append(pt[0]);	
			else if (nDimType == _kRight)
				ptRoomsY.append(pt[1]);	
			else
			{
				ptRoomsY.append(pt[0]);	
				ptRoomsY.append(pt[1]);	
				//pt[0].vis(6);				
			}												
		}	
	}
	
// collect load bearing beams
	if (nDimObj==7 && el.zone(nZn).dH()>0)
	{
		// temporarly create a beam in modelspace which has the shape of the zone to find intersecting beams
		Beam bmTest;
		Body bd(el.plEnvelope(el.zone(nZn).ptOrg()), el.zone(nZn).vecZ()*el.zone(nZn).dH(),1);
		bmTest.dbCreate(bd,vx,vy,vz);
		
		bd.vis(1);
		Vector3d vzView = _ZW;
		vzView.transformBy(ps2ms);
		Group grAll[] = Group().allExistingGroups()	;
		Beam bmGroup[0],bmX[0],bmY[0];
		Point3d ptZn1 = el.zone(nZn).ptOrg();
		Point3d ptZn2 = el.zone(nZn).ptOrg()+el.zone(nZn).vecZ()*el.zone(nZn).dH();
		
		for (int g=0;g<grAll.length();g++)
		{
			// get all entities
			Entity entGr[0];
			entGr=grAll[g].collectEntities(true,Beam(),_kModelSpace);	
			for (int e=0;e<entGr.length();e++)
			{
				Beam bm = (Beam)entGr[e];
				Element elBm = bm.element();
				if (bmGroup.find(bm)<0 && !elBm.bIsValid())
					bmGroup.append(bm);
			}
		}

		// filter and sort horizontals
		bmGroup= vzView.filterBeamsPerpendicularSort(bmGroup);
		bmGroup = bmTest.filterBeamsCapsuleIntersect(bmGroup);
		if (bmTest.bIsValid())
			bmTest.dbErase();
			
		// filter X/Y
		bmX= vx.filterBeamsPerpendicular(bmGroup);
		bmY= vy.filterBeamsPerpendicular(bmGroup);
		//for (int e=0;e<bmX.length();e++)	bmX[e].realBody().vis(1);
		//for (int e=0;e<bmY.length();e++)	bmY[e].realBody().vis(3);	
		
		for (int e=0;e<bmX.length();e++)
		{
			ptDimY.append(bmX[e].quader().pointAt(-1,-1,-1));
			ptDimY.append(bmX[e].quader().pointAt(1,1,1));		
		}
		for (int e=0;e<bmY.length();e++)
		{
			ptDimX.append(bmY[e].quader().pointAt(-1,-1,-1));
			ptDimX.append(bmY[e].quader().pointAt(1,1,1));		
		}
		for (int e=0;e<ptDimY.length();e++)	ptDimY[e].vis(5);
		/*
		Point3d ptModel = _Pt0;
		ptModel.transformBy(ps2ms);
	DimLine dlX(ptModel , vy, vx); 
	ptDimX.append()
	ptDimX.append(dlX.collectDimPoints(bmX,nDimType));
	DimLine dlY(ptModel , vx, vy); 
	ptDimY.append(dlY.collectDimPoints(bmY,nDimType));
		for (int e=0;e<ptDimX.length();e++)	ptDimX[e].vis(5);	*/
	}
		
	

//vis Gbx points in debug
	if (_bOnDebug){
		Point3d ptRefDebug[0];
		ptRefDebug = ptGbX;
		for (int i = 0; i < ptRefDebug.length(); i++){
			ptRefDebug[i].transformBy(ms2ps);
			//ptRefDebug[i].vis(6);
		}
	}
		
// get the size of the viewport
	PLine plVP;
	Vector3d vecVP = _XW*.5*vp.widthPS()+_YW*.5*vp.heightPS();
	plVP.createRectangle(LineSeg(vp.ptCenPS()-vecVP,vp.ptCenPS()+vecVP),_XW,_YW);
	PlaneProfile ppVp(plVP);
					
//tslFilter	
	if (nDimObj == 2 || nDimObj == 5 || sTSLName!="")
	{
		if (_bOnDebug && nDebugTsl)reportNotice("\nStart TSL Dim Collection...");
		
		
		// create a pp to collect valid points
		PlaneProfile ppValid = ppVp;	
		Body bdMargin = bdMarginX;
		bdMargin.addPart(bdMarginY);
		//bdMargin.transformBy(ps2ms);
		if (bdMargin.volume()>pow(dEps,3))
		{
			if (_bOnDebug && nDebugTsl)reportNotice("\n   with margin");
			bdMargin.transformBy(ms2ps);
			PlaneProfile pp = bdMargin.shadowProfile(Plane(_PtW,_ZW));
			ppValid.intersectWith(pp);
			
		}
		ppValid.transformBy(ps2ms);//version  value="1.69"
		ppValid.vis(6);
		
		
		TslInst tslList[] = el.tslInst();
		if (tslList.length()> 0)
			for (int i = 0; i < tslList.length(); i++) 
			{
			// validate include/exclude colors
				// include colors defined, but this color does not match one
				if (nIncludeColors.length()>0 && nIncludeColors.find(tslList[i].color())<0) continue;
				// excluzde colors defined, and this color matches
				if (nExcludeColors.length()>0 && nExcludeColors.find(tslList[i].color())>-1) continue;
				
				
				if (sTslNames.find(tslList[i].scriptName().makeUpper())>-1) 
				{
				// skip if exclude color applies
					int nThisColor=tslList[i].color();
					String s = tslList[i].scriptName();
					if (_bOnDebug && nDebugTsl)reportNotice("\n" + s);
					if (nExcludeColors.find(tslList[i].color())>-1)
						continue;
					
					
					Map map = tslList[i].map();
					if (_bOnDebug && nDebugTsl)reportNotice("\n   " + tslList[i].scriptName() + " at " + tslList[i].ptOrg());
					int bSkipX, bSkipY;
					Vector3d vxTool;
					if (map.hasVector3d("vx"))
					{
						if (_bOnDebug && nDebugTsl)reportNotice("\n      has Tool Vector");
						vxTool = map.getVector3d("vx");

						if(!vxTool.isParallelTo(vecX))
						{
							//vecX.vis(tslList[i].ptOrg(),31);					
							vxTool.vis(tslList[i].ptOrg(),1);											
							bSkipX=true;
						}
						if(!vxTool.isParallelTo(vecY))	
						{
							vxTool.vis(tslList[i].ptOrg(),3);							
							bSkipY=true;
						}
						
					}
					if (_bOnDebug && nDebugTsl)reportNotice("\n      bSkipX" +bSkipX + " bSkipY" +bSkipY );
					
					bDrawDim  = TRUE;
					setDependencyOnEntity(tslList[i]);
					Point3d pt;
					String sArKey[] = {"pLayoutDimU","pLayoutDimO","pLayoutDimM","pLayoutDimL","pLayoutDimR"};
					
					
				// collect any point from map which is inside the element contour	
					for (int m = 0; m < map.length(); m++)
					{
						String key = map.keyAt(m);
						if (_bOnDebug && nDebugTsl)reportNotice("\n      key in map found" + key);
						int n = sArKey.find(key);
						if (n>-1)
						{
							if (_bOnDebug && nDebugTsl)reportNotice("\n      Point found with key " + key);
							pt = map.getPoint3d(key);
							if (ppValid.pointInProfile(pt)!=_kPointOutsideProfile && n<=2)
								ptDimY.append(pt);
							if (ppValid.pointInProfile(pt)!=_kPointOutsideProfile && n>=2)
								ptDimX.append(pt);								
						}					
					}
					
					if (tslList[i].map().hasPoint3d("pLayoutDimU"))
					{
						if (_bOnDebug && nDebugTsl)reportNotice("\n      Point found with key pLayoutDimU");
						ptDimY.append(tslList[i].map().getPoint3d("pLayoutDimU"));
					}
					if (tslList[i].map().hasPoint3d("pLayoutDimO"))
					{
						if (_bOnDebug && nDebugTsl)reportNotice("\n      Point found with key pLayoutDimO");
						ptDimY.append(tslList[i].map().getPoint3d("pLayoutDimO"));		
					}			
					if (tslList[i].map().hasPoint3d("pLayoutDimM"))
					{
						if (_bOnDebug && nDebugTsl)reportNotice("\n      Point found with key pLayoutDimM");
						ptDimX.append(tslList[i].map().getPoint3d("pLayoutDimM"));
						ptDimY.append(tslList[i].map().getPoint3d("pLayoutDimM"));
					}
					if (tslList[i].map().hasPoint3d("pLayoutDimL"))
					{
						if (_bOnDebug && nDebugTsl)reportNotice("\n      Point found with key pLayoutDimL");
						ptDimX.append(tslList[i].map().getPoint3d("pLayoutDimL"));
					}
					if (tslList[i].map().hasPoint3d("pLayoutDimR"))
					{
						if (_bOnDebug && nDebugTsl)reportNotice("\n      Point found with key pLayoutDimR");					
						ptDimX.append(tslList[i].map().getPoint3d("pLayoutDimR"));
					}
						
					int bHasPoint;
					for (int j = 0; j <tslList[i].map().length(); j++)
					{

						// collect extra dim points	
						if (map.hasPoint3d("ptExtraDim" + j)){
							if (_bOnDebug && nDebugTsl)reportNotice("\n      Point found with key ptExtraDim" + j);	
							pt = map.getPoint3d("ptExtraDim" + j);
							Point3d ptTestOutside = pt;
							// set flag if this tsl has special dimpoints
							//if (tslList[i].map().hasPoint3d(j))
							bHasPoint=TRUE;	
							//ptTestOutside .transformBy(ms2ps);		
							if(ppValid.pointInProfile(ptTestOutside)!=_kPointOutsideProfile)
							{
								//pt.vis(6);
								// validate if tsl has published vectors vx, vy and vz and test for parallelism to vOrder
								if (!bSkipX)
								{		
									if (_bOnDebug && nDebugTsl)reportNotice("\n         appending to X");			
									ptDimX.append(pt);
									pt.vis(4);
								}
								if (!bSkipY)
								{
									if (_bOnDebug && nDebugTsl)reportNotice("\n         appending to Y");	
									ptDimY.append(pt);	
									pt.vis(3);							
								}
									
							}
							else
								pt.vis(1);	
							//ptDimX.append(map.getPoint3d("ptExtraDim" + j));	 
							//ptDimY.append(map.getPoint3d("ptExtraDim" + j));	
						}
					}
					if (!bHasPoint && ppValid.pointInProfile(tslList[i].ptOrg())!=_kPointOutsideProfile)
					{
						// validate if tsl has published vectors vx, vy and vz and test for parallelism to vOrder
						if (!bSkipX)
							ptDimX.append(tslList[i].ptOrg());
						if (!bSkipY)
							ptDimY.append(tslList[i].ptOrg());	
					}					
				}					
		}
		if (nBeamtypes.length()>0 || sTSLName!="")
			bDrawDim  = TRUE;	
	}
	else
		bDrawDim  = TRUE;

// append refpoints
	if (ptRefX.length() > 0 && (ptBmX.length() > 0 || ptGbX.length() > 0 || ptDimX.length() > 0 || op.length() > 0  || opRoof.length() > 0 || ptRoomsX.length()>0)){
		ptDimX.append(ptRefX[0]);
		ptDimX.append(ptRefX[ptRefX.length()-1]);
		//for (int i = 0; i < ptRefX.length(); i++){
		//	ptRefX[i].transformBy(ms2ps);
		//	ptRefX[i].vis(0);	
		//}
		
	}
	if (ptRefY.length() > 0 && (ptBmY.length() > 0  || ptGbY.length() > 0 || ptDimY.length() > 0 || op.length() > 0 || opRoof.length() > 0 || ptRoomsY.length()>0)){
		ptDimY.append(ptRefY[0]);
		ptDimY.append(ptRefY[ptRefY.length()-1]);
	
	}
	
// store dim points
	if(nDimObj==0)
	{
		ptDimX.append(ptBmX);
		ptDimY.append(ptBmY);
	}
	else if(nDimObj==1)
	{
		ptDimX.append(ptGbX);
		ptDimY.append(ptGbY);
	}
	ptDimX.append(ptLogX);
	ptDimY.append(ptLogY);
	ptDimX.append(ptOpX);
	ptDimY.append(ptOpY);
	ptDimX.append(ptElX);
	ptDimX.append(ptRoomsX);
	ptDimY.append(ptRoomsY);


// add context trigger to enable/disable points outside of the viewport
	int bAddPointsOutside = _Map.getInt("AddPointsOutside");
	String sTriggerAddPointsOutside= T("|Add points outside viewport|");
	if (bAddPointsOutside) sTriggerAddPointsOutside= T("|Ignore points outside viewport|");
	addRecalcTrigger(_kContext, sTriggerAddPointsOutside);
	if (_bOnRecalc && _kExecuteKey==sTriggerAddPointsOutside) 
	{
		String sTxt;
		if (bAddPointsOutside ==true)
		{
			sTxt="\n*** " + T("|Dimension permanently changed not to show dimpoints outside of viewport.|") + " ***";
			bAddPointsOutside = false;
		}
		else
		{
			sTxt="\n*** " + T("|Dimension permanently changed to show dimpoints outside of viewport.|") + " ***";
			bAddPointsOutside =true;
		}
		_Map.setInt("AddPointsOutside",bAddPointsOutside);
		
		
		reportMessage("\n" + sTxt);
		setExecutionLoops(2);
		
	}	

// validate points if in bounds of viewport if disabled (enabled is default)
	if(!bAddPointsOutside)
	{
		PLine plView;
		plView.createRectangle(LineSeg(vp.ptCenPS()-0.5*(_XW*vp.widthPS()+_YW*vp.heightPS()),vp.ptCenPS()+0.5*(_XW*vp.widthPS()+_YW*vp.heightPS())),_XW,_YW);
		plView.transformBy(ps2ms);
		plView.vis(3);
		PlaneProfile ppView(plView);
		Point3d ptsTest[0];
		ptsTest	=ptDimX;
		for (int xy=0;xy<2;xy++)
		{
			String sTxt2="X";
			if (xy==0)	ptsTest=ptDimX;
			else 
			{
				ptsTest=ptDimY;
				sTxt2="Y";
			}
	
			int nNumRemoved;
			for (int i =ptsTest.length()-1; i>=0; i--)
				if (ppView.pointInProfile(ptsTest[i])==_kPointOutsideProfile)
				{
					ptsTest.removeAt(i);
					nNumRemoved++;
				}
			String sTxt;	
			if (nNumRemoved==1) sTxt = T("|1 dimpoint is outside of the viewport.|");
			else if (nNumRemoved>1) sTxt =nNumRemoved + " " + T("|dimpoints are outside of the viewport.|") ;
			if (nNumRemoved>0)
			{
				sTxt += " " + T("|Dimension might be incomplete or with wrong reference in|") + " " + sTxt2;
				reportMessage("\n" + sTxt);
				nNumRemoved=0;	
			}
		// reassign filtered points	
			if (xy==0)ptDimX=ptsTest;
			else ptDimY=ptsTest;
		}
	}


	
	for (int i = 0; i < ptRoomsX.length(); i++)
	{
		ptRoomsX[i].transformBy(ms2ps);
		ptRoomsX[i].vis(1);
	}
		
		
	ptDimX= Line(pt0ms,nDimDirX * vecX).orderPoints(ptDimX);
	ptDimY= Line(pt0ms,nDimDirY * vecY).orderPoints(ptDimY);
	for (int i = 0; i < ptDimX.length(); i++)
	{
		ptDimX[i].transformBy(ms2ps);
		ptDimX[i].vis(3);
	}
	for (int i = 0; i < ptDimY.length(); i++)
	{
		ptDimY[i].transformBy(ms2ps);
		ptDimY[i].vis(30);
	}
		
// declare dim
	Dim dimX(dlX,  ptDimX, "<>",  "<>",nDispDelta, nDispChain); 
	Dim dimY(dlY,  ptDimY, "<>",  "<>",nDispDelta, nDispChain);

	Point3d ptXExtreme[0], ptYExtreme[0];
	if (ptDimX.length() >= 2){
		ptXExtreme.append(ptDimX[0]);
		ptXExtreme.append(ptDimX[ptDimX.length()-1]);			
	}
	if (ptDimY.length() >= 2){
		ptYExtreme.append(ptDimY[0]);
		ptYExtreme.append(ptDimY[ptDimY.length()-1]);			
	}
	Dim dimXExtreme(dlX,  ptXExtreme, "<>",  "<>",nDispExtremes ); 
	Dim dimYExtreme(dlY,  ptYExtreme, "<>",  "<>",nDispExtremes ); 
	dimXExtreme.setReadDirection(-_XW + _YW);
	dimYExtreme.setReadDirection(-_XW + _YW);
	dimX.setReadDirection(-_XW + _YW);
	dimY.setReadDirection(-_XW + _YW);
	
// define if delta needs to be on top	
	if (nDisplayOnTop == 1 || nDisplayOnTop == 3)
		dimX.setDeltaOnTop(false);
	if (nDisplayOnTop == 2 || nDisplayOnTop == 3)
		dimY.setDeltaOnTop(false);	
	if (nDisplayOnTopExtremes== 1 || nDisplayOnTopExtremes== 3)
		dimXExtreme.setDeltaOnTop(false);	
	if (nDisplayOnTopExtremes== 2 || nDisplayOnTopExtremes== 3)
		dimYExtreme.setDeltaOnTop(false);			

			
// draw
	//Grippoints
	if (nDisplayModeExtremes== 2)// do not display extremes 
		_PtG.setLength(0);
	else{
		if (_PtG.length() <= 0){
			_PtG.append(_Pt0 - _YW * U(15));	
			_PtG.append(_Pt0 - _XW * U(15));	
		}
		//relocate
		_PtG[0] = _PtG[0] - _XW * _XW.dotProduct(	_PtG[0] - _Pt0);
		_PtG[1] = _PtG[1] - _YW * _YW.dotProduct(	_PtG[1] - _Pt0);
	}

	if (bDrawDim && (sDimDir == sArDimDir[0] || sDimDir == sArDimDir[2]))	{
		if (ptDimX.length() >= 2){
			// Extremes or Both
			if (nDisplayModeExtremes != 2) { 
				//dimXExtreme.transformBy(ms2ps);
				dimXExtreme.transformBy(_PtG[0] - _Pt0);
				dp.draw(dimXExtreme);
			}
			//delta or chain of object
			if ((nDispDelta != _kDimNone || nDispChain != _kDimNone) && nDisplayModeExtremes<=2){
				//dimX.transformBy(ms2ps);
				dp.draw(dimX);			
			}
		}
	}
	if (bDrawDim && (sDimDir == sArDimDir[1] || sDimDir == sArDimDir[2]))	{	
		if (ptDimY.length() >= 2){
			// Extremes or Both
			if (nDisplayModeExtremes != 2) { 
				//dimYExtreme.transformBy(ms2ps);
				dimYExtreme.transformBy(_PtG[1] - _Pt0);
				dp.draw(dimYExtreme);
			}
			// delta or chain of object
			if ((nDispDelta != _kDimNone || nDispChain != _kDimNone) && nDisplayModeExtremes<=2){			
				//dimY.transformBy(ms2ps);
				dp.draw(dimY);	
			}	
		}
	}

// Description
	String sDesc = sDescAlias;
	int nDescZn = nZn;
	if (nDimObj == 0)
			nDescZn  = 0;
	else if (nDimObj == 2)
		if (sDesc == "")
			sDesc  = sTSLName;	
	if (sDesc == "")
		if (el.zone(nDescZn).material() != "")
			sDesc =  el.zone(nDescZn).material();
		else
		sDesc = sDimObj;	
	if ((bDrawDim || _bOnDebug) && (ptDimX.length() > 0 || ptDimY.length() > 0))
		dp.draw(sDesc, _Pt0, _XW, _YW,0,0);	
	
// show opening size
	if (nShowOpSize > 0)
	{
		// 0 = None
		// 1 = Size
		// 2 = Elevations
		// 3 = Offsets
		// 4 = Size & Elevations
		// 5 = Size & Offsets
		// 6 = Elevations & Offsets
		// 7 = All		
		
		Opening op[0];
		op = el.opening();

		Sheet shOp[0];
		PlaneProfile ppZn;
		if (nShowOpSize == 3 || nShowOpSize == 5 || nShowOpSize == 6 || nShowOpSize == 7 )
		{
			// collect sheets of selected zone
			Sheet shAux[] = el.sheet(nZn);
			
			for (int i = 0; i < shAux.length(); i++)
			{	
				PlaneProfile ppAux = shAux[i].profShape();//shAux[i].realBody().shadowProfile(Plane(shAux[i].ptCen(), shAux[i].vecZ()));
				
				int bAdd;
				// exclude color
				if (nExcludeColors.find(shAux[i].color())<0 && shAux[i].myZoneIndex() == nZn && sIncludeColor == "")
					bAdd = true;
				// exclusive color
				else if(shAux[i].myZoneIndex() == nZn &&  nIncludeColors.find(shAux[i].color())>-1)
					bAdd = true;	
					
				if (bAdd)
				{
					shOp.append(shAux[i]);	
					if (ppZn.area() < U(1)*U(1))
						ppZn = ppAux;//shAux[i].profShape();
					else
						ppZn.unionWith(ppAux);//shAux[i].profShape());
				}	
			}		
		}

		
		for (int i = 0; i < op.length(); i++)
		{
			Point3d ptOpMid;
			ptOpMid.setToAverage(op[i].plShape().vertexPoints(TRUE));
			ptOpMid.transformBy(ms2ps);
			ptOpMid.vis(3);	
			
			dp.draw(op[i].description(),ptOpMid,_XW,_YW,0,1.5);
		// size
			if (nShowOpSize == 1 || nShowOpSize == 4 || nShowOpSize == 5 || nShowOpSize == 7 )
			{
				String sTxt1, sTxt2;
				sTxt1.formatUnit(op[i].width(), sDimStyle);
				sTxt2.formatUnit(op[i].height(), sDimStyle);
				dp.draw(sTxt1 + "x" + sTxt2,ptOpMid,_XW,_YW,0,-1.5);
			}
		// elevations
			if (nShowOpSize == 2 || nShowOpSize == 4 || nShowOpSize == 6 || nShowOpSize == 7 )
			{
				String sTxt;
				sTxt.formatUnit((op[i].sillHeight() - ptOrg.Z()), sDimStyle);
				sTxt = T("|Sill h.|") + ":" + sTxt;
				dp.draw(sTxt ,ptOpMid,_XW,_YW,0,-4.5);
				sTxt.formatUnit((op[i].headHeight() - ptOrg.Z()), sDimStyle);
				sTxt = T("|Head h.|") + ":" + sTxt;
				dp.draw(sTxt ,ptOpMid,_XW,_YW,0,-7.5);				
			}
		// offsets
			ptOpMid.transformBy(ps2ms);
			if (nShowOpSize == 3 || nShowOpSize == 5 || nShowOpSize == 6 || nShowOpSize == 7 )
			{
				// opening shape
				PLine plOp = op[i].plShape();
				PlaneProfile ppOp(plOp);
				//ppOp.shrink(-U(10));
				// get a sheets-pp which intersects with opening
				ppOp.intersectWith(ppZn);
				ppOp.vis(4);			
				// collect segments of opening shape
				Point3d ptOp[] = plOp.vertexPoints(FALSE);
				for (int p = 0; p < ptOp.length()-1; p++)
				{
					Vector3d vxLs, vyLs, vzLs;
					LineSeg ls(ptOp[p],ptOp[p+1]);
					vxLs = ptOp[p+1]-ptOp[p];				vxLs.normalize();
					vzLs = -el.vecZ();//zone(nZn).vecZ();
					vyLs = vxLs.crossProduct(vzLs);
					PLine pl(vz);
					double dX, dY;
					dX = U(100);
					dY = abs(vyLs.dotProduct(ls.ptMid()-ptOpMid));
					pl.createRectangle(LineSeg(ls.ptMid()- (vxLs*dX-vyLs*dY),ls.ptMid()+ (vxLs*dX)), vxLs, vyLs);
					pl.vis(2);
					// get the pp to be dimensioned
					PlaneProfile ppDim(pl);
					ppDim.intersectWith(ppOp);
					if (ppDim.area()>pow(U(1),2))
					{
						LineSeg lsDim = ppDim.extentInDir(vyLs);
						lsDim.vis(93);
						lsDim.transformBy(ms2ps);
						vxLs.transformBy(ms2ps);
						vyLs.transformBy(ms2ps);
	
						Point3d ptDimOp[0];
						ptDimOp.append(lsDim.ptStart());
						ptDimOp.append(lsDim.ptEnd());
										
						DimLine dlOp(lsDim.ptMid(), vyLs, vyLs.crossProduct(-_ZW));
						Dim dimOp(dlOp,  ptDimOp, "<>",  "<>",nDispDelta, _kDimNone);
						dimOp.setReadDirection(-_XW+_YW);
						dp.draw (dimOp);
					}
					
				}
			}
		
		}
	}

// show margins in debug mode
	if (_bOnDebug){
		bdMarginX.transformBy(ms2ps);
		bdMarginX.vis(2);
		bdMarginY.transformBy(ms2ps);
		bdMarginY.vis(1);
	}

// offsets and angles
	if (nShowOffsetsAngles>0)
	{
		// nShowOffsetsAngles
		// 0 = none
		// 1 = to frame
		// 2 = to frame with angles
		// 3 = to contour
		// 4 = to contour with angles	

		// filter genbeams to use and build a planeprofile of it
		GenBeam gbThis[0];
		PlaneProfile ppThis;		
		for (int i = 0; i < gbThisZone.length(); i++)
		{	
			int bAdd;
			// exclude color
			if (nExcludeColors.find(gbThisZone[i].color())<0 && sIncludeColor == "")
				bAdd = true;
			// exclusive color
			else if(nIncludeColors.find(gbThisZone[i].color())>-1)
				bAdd = true;	
				
			if (bAdd)
			{
				gbThis.append(gbThisZone[i]);	
				if (gbThisZone[i].bIsKindOf(Beam()))
				{
					int n = gbAll.find(gbThisZone[i]);
					Body bd;
					if (n>-1) bd=bdGbAll[n];
					if (ppThis.area() < pow(U(1),2))
						ppThis= bd.shadowProfile(Plane(ptOrg,vz));
					else
						ppThis.unionWith(bd.shadowProfile(Plane(ptOrg,vz)));
				}
				else if (gbThisZone[i].bIsKindOf(Sheet()))
				{
					Sheet shThis = (Sheet)gbThisZone[i];
					if (ppThis.area() < pow(U(1),2))
						ppThis= shThis .profShape();
					else
						ppThis.unionWith(shThis.profShape());
				}				
				else if (gbThisZone[i].bIsKindOf(Sip()))
				{
					Sip sip= (Sip)gbThisZone[i];
					PlaneProfile ppSip(sip.plEnvelope());
					PLine pl[] = sip.plOpenings();
					for (int o=0;o<pl.length();o++)
						ppSip.joinRing(pl[o],_kSubtract);
					if (ppThis.area() < pow(U(1),2))
						ppThis= ppSip;
					else
						ppThis.unionWith(ppSip);
				}	
			}	
		}
		
	// get outer contour of frame
		PlaneProfile ppFrameOuter=ppFrame;
		ppFrameOuter.shrink(-U(10));// close minor gaps
		ppFrameOuter.shrink(U(10));
		PLine plRings[]=ppFrameOuter.allRings();
		int bIsOp[] = ppFrameOuter.ringIsOpening();
		ppFrameOuter.removeAllRings();
		for (int r=0;r<plRings.length();r++)
			if (!bIsOp[r])
			{
				ppFrameOuter.joinRing(plRings[r],_kAdd);

			}
	// assign ref contour
		PlaneProfile ppRef = ppFrameOuter;
		if (nShowOffsetsAngles==2)// || nShowOffsetsAngles==4)
			ppRef = ppElement;

		//ppThis.shrink(-U(10));// close minor gaps
		//ppThis.shrink(U(10));			
		ppThis.vis(3);
		//ppRef .vis(5);		

	// get all midVertices of zone pp
		Point3d pt[] = ppThis.getGripEdgeMidPoints();
		Point3d ptGrips[0];
		Vector3d vxSeg[0],vySeg[0];
		plRings=ppThis.allRings();
		bIsOp = ppThis.ringIsOpening();
		// ignore grips on openings
		for (int p=0;p<pt.length();p++)
		{
			int bAdd=true;
			for (int r=0;r<plRings.length();r++)
			{
				Point3d ptClose = plRings[r].closestPointTo(pt[p]);
				double d = Vector3d(ptClose-pt[p]).length();
				if (d<dEps && bIsOp[r])
				{
					bAdd=false;
					break;
				}	
				else if (d<dEps && !bIsOp[r])
					break;
			}
			if (bAdd) 
			{
				Point3d ptClose = ppThis.closestPointTo(pt[p]+(vx+vy)*U(1));
				//ptClose.vis(6);
				Vector3d vxTemp = ptClose-pt[p]; vxTemp.normalize();
				Vector3d vyTemp = vxTemp.crossProduct(vz); vyTemp.normalize();
				
				if (ppThis.pointInProfile(pt[p]+vyTemp*U(1))==_kPointOutsideProfile)
				{
					vxTemp*=-1;
					vyTemp*=-1;	
				}
				//vyTemp.vis(pt[p],1);
			// ignore those which are already appended and on same edge (tolerance issue, only one dime per edge)
				for (int r=0;r<ptGrips.length();r++)
				{
					if (abs(vyTemp.dotProduct(pt[p]-ptGrips[r]))<dEps && vyTemp.isParallelTo(vySeg[r]))	
					{
						//ptGrips[r] = (ptGrips[r]+pt[p])/2;// move to mid
						//ptGrips[r].vis(4);
						bAdd=false;
						break;	
					}
				}
				
				if (bAdd)
				{
					vyTemp.vis(pt[p],20);
					ptGrips.append(pt[p]);	
					vxSeg.append(vxTemp);
					vySeg.append(vyTemp);
					pt[p].vis(94);				
				}

			}
		}// end grip and vector collector
		
	// finally append dimlines
		for (int p=0;p<ptGrips.length();p++)
		{
			ptGrips[p].vis(5);
			Point3d ptClose = ppRef.closestPointTo(ptGrips[p]);
			Vector3d vyClose = ptClose-ptGrips[p];
			vyClose.normalize();
			vyClose = vyClose.crossProduct(vz).crossProduct(-vz);
			//ptClose.vis(6);
			
		// test if the dimension would reference the opposite side of a ring (could happen if sheeting zone has big gaps between sheets)	
			int bIntersectWithRing;
			for (int r=0;r<plRings.length();r++)
			{
				
				if (plRings[r].isOn(ptGrips[p]))
				{
					Plane pnTest(ptGrips[p],vxSeg[p]);
					Point3d ptInt[0];
					ptInt = plRings[r].intersectPoints(pnTest);
					ptInt = Line(ptGrips[p], vySeg[p]).orderPoints(ptInt);//vySeg[p]
					
					double dTest1 = Vector3d(ptInt[0]-ptGrips[p]).length();
					double dTest2 = abs(vySeg[p].dotProduct(ptInt[0]-ptClose));
					double dTest3 = abs(vySeg[p].dotProduct(ptInt[1]-ptClose));
					ptInt[1].vis(4);
					if (ptInt.length()>1 && dTest1>dEps || dTest3<dTest2 || bIsOp[r])
						bIntersectWithRing=true;
					
				}
			}

			if (!vyClose.isParallelTo(vySeg[p]) || bIntersectWithRing) continue;			
			Point3d ptDim[0];
			ptDim.append(ptGrips[p]);ptGrips[p].vis(255);
			ptDim.append(ptGrips[p]+vySeg[p]*vySeg[p].dotProduct(ptClose-ptGrips[p]));
			
		// ignore 0-length dimensions and those where the edges are not parallel	
			Point3d ptNext = ppRef.closestPointTo(ptClose+vxSeg[p]*U(1));
			Vector3d vxRef = ptNext-ptClose; vxRef.normalize();			
			if (Vector3d(ptDim[0]-ptDim[1]).length()<dEps || !vxRef.isParallelTo(vxSeg[p]))continue;
			
		// set the sign of the dimline to visualize positive and negative offsets	
			String sSign;
			if (vyClose.dotProduct(vySeg[p])<0)sSign="-";
			//vyClose.vis(ptGrips[p]+vxSeg[p]*U(10),bIntersectWithRing);			
			//vySeg[p].vis(ptGrips[p],3);
				
			ptDim[0].transformBy(ms2ps);
			ptDim[1].transformBy(ms2ps);
		
			Vector3d vxDim = ptDim[1]-ptDim[0];
			Vector3d vyDim = vxDim.crossProduct(-_ZW);			
			ptDim[0].vis(3);
			ptDim[1].vis(4);					
			DimLine dl(ptDim[0], vxDim , vyDim);
			Dim dim(dl,  ptDim, sSign+"<>",  "<>",nDispDelta, _kDimNone);
			dim.setReadDirection(-_XW+_YW);
			dp.draw(dim);		
		}		
		
		
	}


// assigning
   assignToLayer("0");






















































#End
#BeginThumbnail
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
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%(<[3CK0!RE[XMM8M:33S"'
MA#;))&&>?:J_BZZGTV*W>P@$4><M(J#;^-<YI3P0^+0U\0%$K9+],YXS76>*
MM;L!HTUJDR2RS+A57G'O7S\<1*OAZLZDDG?3NK?YGT,L-&AB*4*<')-:]GYG
M*-XJUV6VPLI6-1RT<>,?C76>"+^6]TR<3R&21)>2QY.17/\`AS3+J^T#44@Q
M^](5=QP#71>$=$N]'AN5NPH9V&W:<\5.7K$.K"I)MQ:>^R+S*6&5&I3BDI)K
M;=G44445]$?-A1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1FBN5\7Q:K+;1"P5C$IW/Y9^;-8UZOLJ;FE>W1&V'I>VJ*F
MVE?JR/7?!J:E=&ZM91#*YRX8<&LZS^'\OG`WETHC':,<FJ%OXRU>R3RIPLA`
MP/-7!I[^.]4>'RUBA5SQN`_I7@2K9;.?M)1=^Q]%"AFD(>SC)6[G<[K#0=."
MEEA@C''J?\36%I/C'^T-9:T-N1"YQ$P'(^M<S%I6O>()D:?SC'_STEX`KN]$
M\/6NBQ90;YR/FD(Y_"NRC6Q&(J1]E'DIKOU."O0PV&IR]K+GJ/MT-JBBBO9/
M&"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@"I-8VMP09;:-R#G)44BZ;9(Y=;2$,>^P5<HJ/9PO>R*YYI6NQ````!
M@#M2T459(4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
C`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`'_]D4
`










































#End