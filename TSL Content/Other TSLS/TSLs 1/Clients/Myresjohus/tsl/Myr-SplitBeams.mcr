#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
20.02.2009  -  version 1.00



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Create areas to apply sheeting distribution.
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.05" date="17 February 2009"></version>

/// <history>
/// AJ - 1.00 - 19.01.2009 - Pilot version
/// </history>

//Script uses mm
Unit (1,"mm");
double dEps = U(.001,"mm");

String sArBmCode[]={"BKK1","BK1"};

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);
//Insert

if( _bOnInsert )
{
	//Erase after 1 cycle
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	//Showdialog
	if (_kExecuteKey=="")
	showDialog();

	PrEntity ssE(T("|Select one or more elements|"), ElementRoof());
	if (ssE.go())
	{
		_Element = ssE.elementSet();
	}
	return;
}//End bOnInsert

Element arAllElements[0];
arAllElements =_Element;

for( int e=0;e<arAllElements.length();e++ )
{
	ElementRoof el = (ElementRoof)arAllElements[e];
	if( !el.bIsValid() ){
		continue;
	}
	
	//CoordSys
	CoordSys csEl = el.coordSys();
	Vector3d vxEl = csEl.vecX();
	Vector3d vyEl = csEl.vecY();
	Vector3d vzEl = csEl.vecZ();
	_Pt0=csEl.ptOrg();
	
	Plane plnZ (csEl.ptOrg(), vzEl);
	
	Beam bmAll[]=el.beam();
	
	if (bmAll.length()<1)
	{
		eraseInstance();
		return;
	}
	
	Beam bmAllJoist[0];
	Beam bmToSplit[0];
	for (int i=0; i<bmAll.length(); i++)
	{
		if (sArBmCode.find(bmAll[i].beamCode().token(0), -1)!=-1)
			bmToSplit.append(bmAll[i]);
		if (bmAll[i].type()==_kDakCenterJoist)
			bmAllJoist.append(bmAll[i]);
	}
	
	for (int i=0; i<bmToSplit.length(); i++)
	{
		Beam bm=bmToSplit[i];
		PlaneProfile ppBm (csEl);
		ppBm=bm.realBody().shadowProfile(plnZ);
		ppBm.shrink(U(2));
		Beam bmArValidJoist[0];
		for (int j=0; j<bmAllJoist.length(); j++)
		{
			Beam bmJoist=bmAllJoist[j];
			PlaneProfile ppBmJoist (csEl);
			ppBmJoist=bmJoist.realBody().shadowProfile(plnZ);
			ppBmJoist.shrink(U(2));
			ppBmJoist.intersectWith(ppBm);
			if (ppBmJoist.area()>U(1)*U(1))
				bmArValidJoist.append(bmJoist);
			bmJoist.vecX().vis(bmJoist.ptCen(), 1);
		}
		
		bmArValidJoist=(-bm.vecX()).filterBeamsPerpendicularSort(bmArValidJoist);
		for (int j=0; j<bmArValidJoist.length(); j++)
		{
			Beam bmJoist=bmArValidJoist[j];
			Point3d ptTo=bmJoist.ptCen()+bmJoist.vecD(bm.vecX())*bmJoist.dD(bm.vecX())*0.5; ptTo.vis(1);
			Point3d ptFrom=bmJoist.ptCen()-bmJoist.vecD(bm.vecX())*bmJoist.dD(bm.vecX())*0.5; ptFrom.vis(2);
			bm.dbSplit(ptTo, ptFrom);
		}
		
	}
}

//Erase this tsl.
eraseInstance();
return;

#End
#BeginThumbnail

#End
