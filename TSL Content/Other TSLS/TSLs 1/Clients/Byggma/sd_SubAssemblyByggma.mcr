#Version 8
#BeginDescription
Version 1.2   as@hsb-cad.com   25.03.2009








#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/// <summary>
/// Consumes the subAssembly entity and dimensions the extreme points with all the sheets attached in this subAssmebly to the main beam
/// </summary>

/// <insert>
/// This tsl is only executed by the shopdraw engine and to use it one
/// needs to append it to the ruleset of a multipage style.
/// </insert>

/// <command name="Hundegger" Lang=en>
// If the user only wants to show the plates with After or Before Hundegger information
/// 'Hundegger;0' Only show the plates if subLabel 2 equals BH (before hundegger)
/// 'Hundegger;1' Only show the plates if subLabel 2 equals AH (after hundegger)
/// </command>

/// <remark>
/// Multiple entries of command names are to be separated by a semikoln ';'. The sequence of the command names
/// determines the sequence of the additional strings at the dimpoint
/// </remark>

/// <version  value="1.01" date="20.03.2009"></version>

/// <history>
/// AS - 1.00 - 04.03.2009 - Pilot version
/// AS - 1.01 - 20.03.2009 - Removed stereoTypes and used ptExtreme
/// AS - 1.02 - 25.03.2009 - Command <Hundegger> added
/// </history>

// basics and props
	U(1,"mm");
	double dEps = U(0.1);
	
	int bReportViews = false;
	int bReportOptions = false;

	if( _bOnInsert ){
		_Entity.append(getTslInst(T("|Select a subAssembly|")));
		_Pt0 = getPoint(T("Select a point"));
		return;
	}

	TslInst tsl;
	if( _Entity.length()>0 )
		tsl= (TslInst)_Entity[0]; // when the shopdraw engine calls this Tsl, the _Entity array contains the Beam
		
	if( !tsl.bIsValid() ){
		reportMessage("\n"+scriptName() +": " + T("|No sub-assembly found. Instance erased.|"));
		eraseInstance();
		return;
	}
	
	Beam bm;
	Beam arBmSubAssembly[] = tsl.beam();	
	if( arBmSubAssembly.length() > 0 )
		bm = arBmSubAssembly[0];
	
	if( !bm.bIsValid() ){
		reportMessage("\n"+scriptName() +": " + T("|No beam found. Instance erased.|"));
		eraseInstance();
		return;
	}
	
	Map mapTsl = tsl.map();
	Entity arSubEnt[0];
	for( int i=0;i<mapTsl.length();i++ ){
		if( mapTsl.hasEntity(i) ){
			Entity ent = mapTsl.getEntity(i);
			arSubEnt.append(ent);
		}
	}
	

// The parent key which is used in definition of a DimRequest is used to group all DimRequests.
	String strParentKey = String("Dim "+scriptName());
	//reportMessage("\n"+scriptName() +": " + T("|DimRequests with key|") + ": "+strParentKey);

	bm.realBody().vis(32);
	Vector3d vxBm= bm.vecX();vxBm.vis(_Pt0,2);
	//if (_ZW.dotProduct(vxBm)<0)	vxBm *= -1;							vxBm.vis(_Pt0,1);
	Vector3d vzBm = bm.vecZ();											vzBm.vis(_Pt0,150);
	Vector3d vyBm = vzBm.crossProduct(vxBm);							vyBm.vis(_Pt0,3);	
	Point3d ptCen = bm.ptCenSolid();
	double dLenSolid = bm.solidLength();
	
	int nDebugColorCounter = 1;

// declare a map for the multipage and store values throughout this script to it
	Map mapMultipage;
	
// the ref points for this beam
// extreme Points
	Point3d ptExtreme[0], ptExtremeY[0],ptExtremeZ[0];
   
// declare the map of options
	Map mapOption;
   
// get multipage entity and it's possible data
	Map mapGenerator = _Map.getMap("Generation");
	Entity entCollector = mapGenerator.getEntity("entCollector");

	if (entCollector.subMapKeys().find("mapMultipage")>=0) 
	{
		mapMultipage = entCollector.subMap("mapMultipage");
		if(mapMultipage.hasPoint3d("ptMin")) ptExtreme.append(mapMultipage.getPoint3d("ptMin"));
		if(mapMultipage.hasPoint3d("ptMax")) ptExtreme.append(mapMultipage.getPoint3d("ptMax"));
       
		// get options from the map of the multipage
		// settings might well be overwritten by the local execute string of this tsl
		mapOption = entCollector.subMap("Options");
	}

	// append user defined map settings to the options map
	// NOTE: the CustomMapSettings and CustomMapTypes need to have the same length !
	String sCustomMapSettings[] = {"HUNDEGGER"};
	String sCustomMapTypes[] = {"int"};
	for (int s = 0;s<sCustomMapSettings.length();s++)	
	{
		for (int i = 0;i<_Map.length();i++)
		{
			if (_Map.keyAt(i).makeUpper()==sCustomMapSettings[s].makeUpper() && _Map.hasString(i))
			{
				if (sCustomMapTypes.length() < s)
					;
				else if (sCustomMapTypes[s] == "int")
					mapOption.setInt(sCustomMapSettings[s],_Map.getString(i).atoi()); 	
				else if (sCustomMapTypes[s] == "double")
					mapOption.setDouble(sCustomMapSettings[s],_Map.getString(i).atof()); 						
				else
					mapOption.setString(sCustomMapSettings[s],_Map.getString(i)); 
			}
		}
	}

	
// report all options set
	if (bReportOptions)
	{
		reportNotice("\nOptions of "+scriptName() + ":");
		for (int i=0;i<mapOption.length();i++)
		{
			if (mapOption.hasDouble(i)) reportNotice("\n   "+mapOption.keyAt(i) +": " + mapOption.getDouble(i));
			else if (mapOption.hasInt(i)) reportNotice("\n   "+mapOption.keyAt(i) +": " + mapOption.getInt(i));
			else if (mapOption.hasString(i)) reportNotice("\n   "+mapOption.keyAt(i) +": " + mapOption.getString(i));		
		}	
		reportNotice("\n");
	}	


// ints
	int nHundegger = mapOption.getInt("Hundegger");
	
// Find the entities connected to this subAssembly
	Sheet arSh[0];
	Beam arBm[0];
	TslInst arTsl[0];
	for (int i=0; i<arSubEnt.length(); i++) {	
		Sheet sh = (Sheet)arSubEnt[i];
		Beam bm = (Beam)arSubEnt[i];
		TslInst tsl = (TslInst)arSubEnt[i];
		
		if( sh.bIsValid() ){
			String sSubLabel2 = sh.subLabel2();
			if( nHundegger == -1 || (nHundegger == 0 && (sSubLabel2 == "BH" || sSubLabel2 == "ABH")) || (nHundegger == 2 && (sSubLabel2 == "AH" || sSubLabel2 == "ABH")) ){
				arSh.append(sh);
				sh.realBody().vis(sh.color());
			}
		}
		else if( bm.bIsValid() ){
			arBm.append(bm);
		}
		else if( tsl.bIsValid() ){
			arTsl.append(tsl);
		}	
	}

//Order sheets
	//Order modules
	for(int s1=1;s1<arSh.length();s1++){
		int s11 = s1;
		for(int s2=s1-1;s2>=0;s2--){
			if( vxBm.dotProduct(arSh[s11].ptCen() - arSh[s2].ptCen()) < 0 ){
				arSh.swap(s2, s11);
				
				s11=s2;
			}
		}
	}

// possible view directions in length
	Vector3d vArView[] = {vyBm};//
	Vector3d vxView,vyView,vzView;
	vxView = vxBm;
	String sStereotypes[]={"BirdsMouth"};	
	
// loop view directions
	for (int v=0; v<vArView.length(); v++) 
	{
		Vector3d vzView = vArView[v];
		Vector3d vyView = vxView.crossProduct(vzView);
		vxView.vis(ptCen  + vxBm * 2 * v * U(100), v);
		vyView.vis(ptCen  + vxBm * 2 * v * U(100), 3);
		vzView.vis(ptCen  + vxBm * 2 * v * U(100), 150);	
		
		Line lnVxView(ptCen, vxView);
		
		Point3d arPtDim[0];
//		arPtDim.append(ptExtreme);
		
		for( int i=0;i<arSh.length();i++ ){
			Sheet sh =arSh[i];
			Point3d arPtSh[] = sh.realBody().allVertices();
			arPtSh = lnVxView.orderPoints(arPtSh);
			if( arPtSh.length() >1 ){
				arPtDim.append(arPtSh[0]);
				arPtDim.append(arPtSh[arPtSh.length() - 1]);
			}
		}
		
		for( int i=0;i<arPtDim.length();i++ ){
			DimRequestPoint dr(strParentKey, arPtDim[i], vxView, vyView);//
			dr.setNodeTextCumm("<>");
			dr.addAllowedView(vzView , true); 
			dr.setStereotype(sStereotypes[v]);//); 			
			addDimRequest(dr);
		}
	}
















#End
#BeginThumbnail


#End
