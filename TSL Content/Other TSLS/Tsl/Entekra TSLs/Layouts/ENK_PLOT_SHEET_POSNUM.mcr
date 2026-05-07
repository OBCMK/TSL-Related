#Version 8
#BeginDescription

V1.5_3October2019__Bugfix when run against wall with no sheeting
V1.4_7August2019_Bugfix in order of safety checks against grip array










#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 5
#KeyWords Layout, Numbering, Sheet
#BeginContents
Unit(1,"inch"); // script uses mm
int bInDebug = projectSpecial() == "db";
PropString sDimLayout(0,_DimStyles,T("DimStyle"));
PropDouble dSize(0,U(1),"Text Size. If 0 uses DimStyle");

String dC[]={"1","1.25","1.5","1.75","2","6","7","8","9","10","11","12","13","14","15"};
double nC[]={1,1.25,1.5,1.75,2,6,7,8,9,10,11,12,13,14,15};

PropString dOffsetV(1,dC,"Vertical Offset",2);
PropString dOffsetH(2,dC,"Horizontal Offset",2);

double nOffsetV=nC[dC.find(dOffsetV)];
double nOffsetH=nC[dC.find(dOffsetH)];
String arAllZones[]={"Use zone index","All"};
PropString strAllZones(3,arAllZones,"Zones to use");
int arZone[]={-5,-4,-3,-2,-1,1,2,3,4,5};
PropInt nZone(1,arZone,"Zone index",5); // index 5 is default

String arYN[]={"Yes","No"};
PropString strMultiply(4,arYN,"Multiply output by 25.4",1);
double dScaleExtra=1;
if(strMultiply==arYN[0])dScaleExtra=25.4;


if (_bOnInsert) {

  Viewport vp = getViewport("Select a viewport"); // select viewport
  _Viewport.append(vp);

  return;
}

// set the diameter of the 3 circles, shown during dragging
setMarbleDiameter(U(4));



// do something for the last appended viewport only
if (_Viewport.length()==0) return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;


CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps

Vector3d vxPS = ms2ps.vecX () ;
Vector3d vyPS = ms2ps.vecY() ;
vxPS.normalize() ;
vyPS.normalize() ;

Element el = vp.element();
Sheet arSh[0];
if(strAllZones ==  arAllZones[1]) arSh.append(el.sheet());
else arSh.append(el.sheet(nZone));

Vector3d vx=el.vecX();//vx.transformBy(ms2ps);
Vector3d vy=el.vecY();//vy.transformBy(ms2ps);

String stElName = el.elementGroup() ;
String stStoredElName = _Map.getString( "CurrentElement" );
//if new tsls have been added to the viewport, grips will need to be reset
if ( _Map.getInt("SheetCount") != arSh.length() && stStoredElName == stElName ) _Map.setInt("Reset", 1 ) ;

//This will set the reset toggle on initial execution
if (! _Map.hasInt( "Reset" ) ) _Map.setInt("Reset", 1 ) ; 

//Set the tsl count for this execution
_Map.setInt( "SheetCount", arSh.length() ) ;


//--If default offset is changed grips will be reset.
if ( _kNameLastChangedProp == "Default position X offset" || _kNameLastChangedProp == "Default position Y offset" )  _Map.setInt( "Reset", 1 ) ;


Display dp(-1); // use color red
dp.dimStyle(sDimLayout); // dimstyle was adjusted for display in paper space, sets textHeight

double dSizeC=dp.textLengthForStyle("w", sDimLayout);

if(dSize>0){
	dp.textHeight(dSize);
	dSizeC= dSize;
}

if (_bOnDebug) {
  // draw the scriptname at insert point
  dp.draw(scriptName() ,_Pt0,_XW,_YW,1,1);
}

String arPos[0]; // posnum
Point3d arPtOrg[0];
Point3d arPtBase[0];

//Work on individual Openning
for (int i=0; i<arSh.length(); i++) {
	Sheet sh=arSh[i];
	
	int Flip=1;
	String strMat=sh.material();strMat.makeUpper();
	if("FOAM".spanIncluding(strMat)=="FOAM")Flip=-1;	
	
	double dH=(sh.solidWidth()/2)/(nOffsetH*Flip);
	double dW=(sh.solidLength()/2)/(nOffsetV*Flip);
	if (sh.vecX().dotProduct(vx) > 0.99)
	{
		dW = (sh.solidWidth() / 2) / (nOffsetH * Flip);
		dH = (sh.solidLength() / 2) / (nOffsetV * Flip);
		
	}

	Point3d ptText=sh.ptCen()+ dW *vy + dH*vx;
	sh.ptCen().transformBy(ms2ps);sh.ptCen().vis(1);
	ptText.transformBy(ms2ps);
	String strPosNum=sh.posnum();
	PLine pl;
	pl.createCircle(ptText,_ZW,U(dSizeC)*2.0);
	//dp.draw(pl);
	//dp.draw(strPosNum,ptText,_XW,_YW,0,0);
	
//	TslInst tsl = arTsl[i];
//	Map mp = tsl.map() ;
	
	Point3d ptCenter = sh.ptCen() ;
	ptCenter.transformBy(ms2ps)  ;
	Point3d ptSheetEdgePaper=sh.ptCen()+ dW *vy + dH*vx;
	ptSheetEdgePaper.transformBy(ms2ps)  ;
	Point3d ptBase = ptSheetEdgePaper;

	arPtOrg.append( ptBase ) ;
	arPos.append( strPosNum ) ;
	arPtBase.append( ptBase ) ;
}

if(bInDebug) reportMessage("\n_Map.getString(\"CurrentElement\") = " + _Map.getString("CurrentElement"));
if(bInDebug) reportMessage("\n_Map.hasPoint3dArray(stElName) = " + _Map.hasPoint3dArray(stElName)); 




//--If viewport group has changed and the element already has a stored grip map reset the grips to the stored array
if (  _Map.getString( "CurrentElement" ) != stElName && _Map.hasPoint3dArray( stElName ) )  
{
	_PtG = _Map.getPoint3dArray( stElName) ;
	if(bInDebug) reportMessage("\nRetreived stored Point Array");
	if(bInDebug) reportMessage("\n_PtG.length()  = " + _PtG.length() );
	
}

addRecalcTrigger( _kContext, "Reset grips to default position" ) ;
if ( _kExecuteKey == "Reset grips to default position" ) 
{
	_Map.setInt( "Reset", 1 ) ;
	if(bInDebug) reportMessage("\nGrip Reset Requested " );	
}

if ( _PtG.length() != arSh.length() ) 
{
	_Map.setInt( "Reset", 1 ) ;
	if(bInDebug) reportMessage("\nSheet Length Mismatch " );	
	if(bInDebug) reportMessage("\n_PtG.length() = " + _PtG.length());
	if(bInDebug) reportMessage("\narSh.length() = " + arSh.length());
}

if (  _Map.getString( "CurrentElement" ) != stElName && ! _Map.hasPoint3dArray( stElName ) ) 
{
	_Map.setInt( "Reset", 1 ) ;
	if(bInDebug) reportMessage("\nBad Element Name or no Point Array " );
	
}

if(bInDebug) reportMessage("\n_Map.getInt(\"Reset\") = " + _Map.getInt("Reset"));

//__If conditions above have set the flag, return grip array to default position
if ( _Map.getInt( "Reset" ) == 1 )
{
	_PtG.setLength(0);
	_PtG = arPtBase;
//	for ( int i=0; i<arPtBase.length() ; i++ ) 
//	{
//		_PtG.append( arPtBase[i]) ;
//	}
}

	
int iStorageIndex = _Map.setString( "CurrentElement", stElName ) ;

//if ( _PtG.length() == 0 ) return;

for ( int i = 0; i < arSh.length(); i++) {
	
	int iXFlag = 1;
	int iYFlag = 0;
	
	if ( ( _PtG[i] - arPtOrg[i] ).dotProduct( vxPS) < 0 ) iXFlag = - 1;
	
	//dp.draw( arPos[i], _PtG[i], vX, vY, iXFlag, iYFlag ) ;
	dp.draw( arPos[i], _PtG[i], _XW, _YW, 0, 0 );
	
	if ((_PtG[i] - arPtOrg[i]).length() > U(0.25))
	{
		PLine plLeader ( _ZW );
		//Edit the number U( # ) to change leader offset from text
		plLeader.addVertex ( _PtG[i] - vxPS * iXFlag * U(.08) );
		
		//Edit the number  U( # ) to change length of horizontal leader portion next to text
		plLeader.addVertex ( _PtG[i] - vxPS * iXFlag * U(.15) );
		plLeader.addVertex ( arPtOrg[i] );
		dp.draw( plLeader );
	}
	PLine pl;
	pl.createCircle(_PtG[i], _ZW, U(dSizeC) * 2.0);
	dp.draw(pl);
	
}

_Map.setInt("Reset", 0 ) ;

 _Map.setPoint3dArray( stElName, _PtG ) ;



//dp.draw(pl);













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