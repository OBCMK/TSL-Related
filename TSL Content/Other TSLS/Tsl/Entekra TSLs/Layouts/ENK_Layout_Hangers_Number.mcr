#Version 8
#BeginDescription

For placing posnums on floor accessories, includes grip control of label placement. Control text color and dimstyle via OPM.  Only beams with specific extrusion profiles are labeled, edit the script to update the list.  Use the context menu to reset grips if they become scrambled or viewport changes ( Select script--> Rt Click --> Custom --> Reset grips to default location ).



















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 2
#KeyWords 
#BeginContents
		/*
	<>--<>--<>--<>--<>--<>--<>--<>____ Craig Colomb _____<>--<>--<>--<>--<>--<>--<>--<>
	
		
	V0.5__28OCT2008__Initial release 
	
	                                                       cc@hsb-cad.com
	<>--<>--<>--<>--<>--<>--<>--<>_____  craigcad.us  _____<>--<>--<>--<>--<>--<>--<>--<>
	
	
	//######################################################################################
	//############################ Documentation #########################################
	<insert>
	Primarily intended to be inserted on layout tabs for display of floor elements
	</insert>
	
	<property name="xx">
	Dimstyle for text height and style.
	</ property >
	
	<command name="xx">
	"Reset grips to default position" removes an grip edits and resets grips to default X,Y offset.
	Changing X or Y offset defaults also resets stored grips.
	</command>
	
	<remark>
	Retrieval of hanger models & information requires that hangers are modeled/inserted 
	by "SimpsonHanger" Tsl.
	</remark>
	//########################## End Documentation #########################################
	//######################################################################################
	
	*date: 09.10.2018
	*version 2.0: adjusted to work with the GE_Floor_hanger_display TSL and reset of the Wall Shopdrawing BOM dimstyle 
	*date: 25.10.2018
	*version 2.1: adjusted to work with the ENK_Floor_hangers TSL and reset of the Shopdrawing Posnum dimstyle 
	*date: 28.12.2020
	*version 2.2: Included new Hanger TSLs 
	*/


	
	Unit(1,"mm"); // script uses mm
	
	double dArOffset[] = {1,1.25,1.5,1.75,2,6,7,8,9,10,11,12,13,14,15} ;
	
	PropDouble dXOff ( 0, dArOffset, "Default position X offset",5) ;
	PropDouble dYOff ( 1, dArOffset, "Default position Y offset",10 ) ;
	
	
	PropString strDimStyle(2,"Shopdrawing BOM", "Dim style") ;
	
	//---Add new profiles to label to the list below.  Entries are surrounded by double quotes, separated by commas, and should be all caps
	String stHangerTsl = "ENK_Floor_Hangers";
	String stHangerTsl1 = "ENK_Floor_Other";
	String stHangerTsl2 = "ENK_Floor_USP";
	String stHangerTsl3 = "ENK_Floor_Simpson";
	
	
	if (_bOnInsert) {	
	      if (insertCycleCount()>1) { eraseInstance(); return; } 
		Viewport vp = getViewport("Select the viewport to place tsl labels on"); // select viewport
	  	_Viewport.append(vp);
		
	  	return;
	}
	
	// set the diameter of the 3 circles, shown during dragging
	setMarbleDiameter(U(4));
	
	Display dp(-1); // use color of entity for labels
	dp.dimStyle(strDimStyle); // dimstyle sets textHeight
	
	// Erase script if Viewport disappears
	if (_Viewport.length()==0) 
	{
		eraseInstance();
		return; 
	}
	Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
	_Viewport[0] = vp; // make sure the connection to the first one is lost
	
	// check if the viewport has hsb data
	if (!vp.element().bIsValid()) return;
	
	//the viewport CS will allow translation of model space points to PS
	CoordSys ms2ps = vp.coordSys();
	double dSc = vp.dScale() ;
	Vector3d vX = ms2ps.vecX () ;
	Vector3d vY = ms2ps.vecY() ;
	vY.normalize() ;
	vX.normalize() ;
	
	//Get the floor element which is displayed in the viewport
	Element el = vp.element();
	String stElName = el.elementGroup() ;
	TslInst arTslsAll[] = el.tslInst(); // collect all tsls
	TslInst arTsl[0];//This array will receive the "SimpsonHanger" Tsls
	
	// build lists of tsls to label
	for (int b=0; b<arTslsAll.length(); b++) { 		
		if(arTslsAll[b].scriptName() == stHangerTsl )arTsl.append(arTslsAll[b]);
		if(arTslsAll[b].scriptName() == stHangerTsl1 )arTsl.append(arTslsAll[b]);
		if(arTslsAll[b].scriptName() == stHangerTsl2 )arTsl.append(arTslsAll[b]);
		if(arTslsAll[b].scriptName() == stHangerTsl3 )arTsl.append(arTslsAll[b]);
	}
	
	//if new tsls have been added to the viewport, grips will need to be reset
	if ( _Map.getInt("tslCount") != arTsl.length()  ) _Map.setInt("Reset", 1 ) ;

	//This will set the reset toggle on initial execution
	if (! _Map.hasInt( "Reset" ) ) _Map.setInt("Reset", 1 ) ; 
	//Set the tsl count for this execution
	_Map.setInt( "tslCount", arTsl.length() ) ;
	
	
	//--If default offset is changed grips will be reset.
	if ( _kNameLastChangedProp == "Default position X offset" || _kNameLastChangedProp == "Default position Y offset" )  _Map.setInt( "Reset", 1 ) ;
	
	String arPos[0]; // posnum
	Point3d arPtOrg[0];
	Point3d arPtBase[0];
	//Loop through tsls and get posnum, center of tsl, default text postition( ptBase)
	for ( int i=0; i < arTsl.length(); i++ ) {
		
		TslInst tsl = arTsl[i];
		Map mp = tsl.map() ;
		
		Point3d ptCenter = mp.getPoint3d( "ptCenter") ;
		ptCenter.transformBy(ms2ps)  ;
		Point3d ptBase = ptCenter + vY * dYOff * dSc  + vX * dXOff * dSc  ;
	
		arPtOrg.append( ptCenter ) ;
		arPos.append( tsl.posnum() ) ;
		arPtBase.append( ptBase ) ;
	}
	
	addRecalcTrigger( _kContext, "Reset grips to default position" ) ;
	if ( _kExecuteKey == "Reset grips to default position" ) _Map.setInt( "Reset", 1 ) ;
	if ( _PtG.length() != arTsl.length() ) _Map.setInt( "Reset", 1 ) ;
	if (  _Map.getString( "CurrentElement" ) != stElName && ! _Map.hasPoint3dArray( stElName ) ) _Map.setInt( "Reset", 1 ) ;
	
	//__If conditions above have set the flag, return grip array to default position
	if ( _Map.getInt( "Reset" ) == 1 )
	{
		Point3d ptNull[0] ;
		_PtG = ptNull ; //Reset grips to null array.
		for ( int i=0; i<arPtBase.length() ; i++ ) 
		{
			_PtG.append( _Pt0) ;
			 _PtG[i] = arPtBase[i] ;
		}
	}
	
	//--If viewport group has changed and the element already has a stored grip map reset the grips to the stored array
	if (  _Map.getString( "CurrentElement" ) != stElName && _Map.hasPoint3dArray( stElName ) )   _PtG = _Map.getPoint3dArray( stElName) ;
	
	//reportMessage( "\n_PtG.length() = " + _PtG.length() + "\narPtOrg.length() = " + arPtOrg.length() 
	//+ "\narTsl.length() = " + arTsl.length() ) ;
	if ( _PtG.length() == 0 ) return;
	for ( int i = 0; i < arTsl.length() ; i++ ) {
		
		int iXFlag = 1 ;
		int iYFlag = 0 ;		
		
		if ( (  _PtG[i]  - arPtOrg[i] ).dotProduct( vX) < 0 ) iXFlag = -1 ;
		
		dp.draw( arPos[i], _PtG[i], vX, vY, iXFlag, iYFlag ) ;
			
		PLine plLeader ( _ZW ) ;
		//Edit the number U( # ) to change leader offset from text
		plLeader.addVertex ( _PtG[i]  - vX * iXFlag * U(.3) ) ;
		
		//Edit the number  U( # ) to change length of horizontal leader portion next to text
		plLeader.addVertex ( _PtG[i] - vX * iXFlag * U(.6) ) ;
		plLeader.addVertex ( arPtOrg[i] ) ;
		dp.draw( plLeader ) ;
		
	}
	
	_Map.setString( "CurrentElement", stElName ) ;
	
	_Map.setInt("Reset", 0 ) ;
	
	_Map.setPoint3dArray( stElName, _PtG ) ;
	

	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	



#End
#BeginThumbnail



























#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HostSettings">
      <dbl nm="PreviewTextHeight" ut="L" vl="0.03937008" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BreakPoints" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End