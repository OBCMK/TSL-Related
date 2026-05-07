#Version 8
#BeginDescription
Modified by: Mick Kelly [mick.kelly@entekra.com]


#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 5
#KeyWords 
#BeginContents
/*
*date: 23.12.2020
*version 1.0: Inclusion of XML data and TSL restructure. 
*
*date: 04.01.2021
*version 1.1: Inclusion of Option to manually enter new fixing type. 
*
*date: 22.04.2021
*version 1.2: Addition of Hardware Info export 
*
*date: 16.07.2021
*version 1.3: Addition of zoning 
*/

Unit( 1, "mm" );
exportToDxi(TRUE) ;


///////////////////////////////////////////////////////////////////////////////////////////////////// Read USP XML /////////////////////////////////////////////////////////////////////////////////////////////////////

String sPath= _kPathHsbCompany+"\\Abbund\\ENKHangers-USP.xml";

String sFind=findFile(sPath);

if (sFind=="")
{
	reportNotice("\n ENKHangers-USP does not exist. Contact Mick");
	eraseInstance();
	return;
}

Map mp1;
mp1.readFromXmlFile(sPath);

String sUser[0];

if (mp1.hasMap("Hangers[]"))
{
	Map mpUsers=mp1.getMap("Hangers[]");
	for(int i=0; i<mpUsers.length(); i++)
	{
		Map mpUser=mpUsers.getMap(i);
		if (mpUser.getString("Hangers")!="Hangers List")
			sUser.append(mpUser.getString("Hangers"));
	}
}

if (sUser.length()==0)
{
	reportNotice("\n ENKHangers-USP does not exist. Contact Mick");
	eraseInstance();
	return;
}

///////////////////////////////////////////////////////////////////////////////////////////////////// Exit USP XML /////////////////////////////////////////////////////////////////////////////////////////////////////


///////////////////////////////////////////////////////////////////////////////////////////////////// Read Fixings XML /////////////////////////////////////////////////////////////////////////////////////////////////////

String sPathFixings= _kPathHsbCompany+"\\Abbund\\ENKHangers-Fixings.xml";

String sFindFixings=findFile(sPathFixings);

if (sFindFixings=="")
{
	reportNotice("\n ENKHangers-Fixings does not exist. Contact Mick");
	eraseInstance();
	return;
}

Map mpFixings;
mpFixings.readFromXmlFile(sPathFixings);

String sFixing[0];

if (mpFixings.hasMap("Fixings[]"))
{
	Map mpFixings=mpFixings.getMap("Fixings[]");
	for(int i=0; i<mpFixings.length(); i++)
	{
		Map mpFixing=mpFixings.getMap(i);
		if (mpFixing.getString("Fixings")!="Fixings List")
			sFixing.append(mpFixing.getString("Fixings"));
	}
}

if (sFixing.length()==0)
{
	reportNotice("\n ENKHangers-Fixings does not exist. Contact Mick");
	eraseInstance();
	return;
}

///////////////////////////////////////////////////////////////////////////////////////////////////// Exit Fixings XML /////////////////////////////////////////////////////////////////////////////////////////////////////

String arSYesNo[] = {T("Yes"), T("No")};
int arNZoneIndex[] = {0,1,2,3,4,5,6,7,8,9,10};
PropInt nZnIndex(16,arNZoneIndex,T("Zone Assignment"),0);




PropString stModel (3, "USP", "Manufacturer", 2 ) ;
stModel.setCategory("HANGER DATA");
stModel.setDescription(T( "Specify the Hanger Manufacturer."  ));
stModel.setReadOnly(true);

String stArType[] = { "Heavy Universal", "Mini Hanger", "Face Hanger", "Top Fix","Concealed"  } ;
PropString stType (1, stArType, "Type", 2 ) ;
stType.setCategory("HANGER DATA");
stType.setDescription(T( "Specify the Hanger Type."  ));

PropString stCode (2, sUser, "Model" ) ;
stCode.setCategory("HANGER DATA");
stCode.setDescription(T( "Specify the Catalogue Code from the Manufacturers Catalog."  ));

PropString stCode2 (13, "", "Code" ) ;
stCode2.setCategory("HANGER DATA");
stCode2.setDescription(T( "Specify the Hanger Code from the Manufacturers Catalog."  ));



String sPlaceN[]={"Joist/Beam to Support","Supporting Beam"};
PropString psPlacement(12, sPlaceN, "Link to Beam");
psPlacement.setCategory("INSTALLATION");
psPlacement.setDescription(T( "Specifies which Beams Element the hanger will be linked to."  ));

String stYN[]={"Factory Fit","Supply Loose"};
PropString psShopInstall(4, stYN, "Supply Option");
psShopInstall.setCategory("INSTALLATION");
psShopInstall.setDescription(T( "Controls whether the hanger is attached to an Element or not."  ));


String stArInverted[] = { "", "Inverted" } ;
PropString stInvert (7, stArInverted, "Position", 2 ) ;
stInvert.setCategory("INSTALLATION");
stInvert.setDescription(T( "If Invested is selected, this will add in a Note to indicate that the hanger is to be installed upside down."  ));



PropString psFixingNotes(11, sFixing, "Fixings List");
psFixingNotes.setCategory("FIXINGS");
psFixingNotes.setDescription(T( "Specifies which Fixings are to be used. Leave BLANK if fixing is not listed and use the Other Fixing Type option instead."  ));

PropString psFixingOther(15, "", "Other Fixing Type");
psFixingOther.setCategory("FIXINGS");
psFixingOther.setDescription(T( "Specifies which Fixings are to be used. if not within Fixings list"  ));

PropString psFixingQTY(14, "", "Fixing QTY");
psFixingQTY.setCategory("FIXINGS");
psFixingQTY.setDescription(T( "Specifies the QTY of Fixings required."  ));

PropString psNotes(5, "", "Hanger Notes");
psNotes.setCategory("ANNOTATION");
psNotes.setDescription(T( "Enter any notes that you want shown with the information of the Hanger."  ));

//PropDouble dTextHeight1(9, U(2), T("Inverted Note Text Height"));
//dTextHeight1.setCategory("DISPLAY");
//dTextHeight1.setDescription(T( "Specify the Height of the Inverted Text Note."  ));
//PropDouble dTextHeight2(10, U(1), T("Hanger (H) Text Height"));
//dTextHeight2.setCategory("DISPLAY");
//dTextHeight2.setDescription(T( "Specify the Height of the Hanger Notation."  ));

//PropDouble pdNum (6, -1, "Posnum" ) ; pdNum.setFormat( _kNoUnit ) ;
//pdNum.setCategory("DISPLAY");
//pdNum.setReadOnly(true);








if ( _bOnInsert ) {
	showDialogOnce();
	 _Beam.append( getBeam("\nSelect Male Beam") );
	 _Beam.append( getBeam("\nSelect Female Beam") );	
}


// Construct coord sys for script from geometry
Vector3d vX = _X0 ;
Vector3d vY = _Y0 ;
Vector3d vZ = _Z0 ;



if ( vZ.dotProduct( _ZW )  <  vY.dotProduct( _ZW )  ) {

	Vector3d v = vY ;
	vY = vZ ;
	vZ = v ;
}

vX.vis(_Pt0, 4) ;
vY.vis(_Pt0, 4) ;
vZ.vis(_Pt0, 4) ;

//--- Uncomment to stretch Male to connection--*************************************
//Cut ct( _Pt0, vX ) ;
//_Beam0.addTool( ct, 1 ) ;

//Get some dimensions from beams
double dMW = _Beam0.dD(vY) ;
double dMH = _Beam0.dD(vZ) ;
double dMF = _Beam1.dD(vX) ;
double dHangThick = U(1);

//export to dxa if linked to element
Element el;

if(psPlacement==sPlaceN[0])
{ 
	el = _Beam[0].element();
}

if(psPlacement==sPlaceN[1])
{ 
	el = _Beam[1].element();
}


if (!el.bIsValid())
{
	if(_Beam.length() > 1)
	{
		el = _Beam[1].element();
	}
}


int nZoneIndex = nZnIndex;
if( nZoneIndex > 5 )
	nZoneIndex = 5 - nZoneIndex;

if (el.bIsValid())
{
	

		assignToElementGroup(el, true, nZoneIndex, 'Z');

 
}


Display dp( -1 ) ;
dp.showInDxa(1);

if ( stType == "Heavy Universal" ) {
	Point3d ptSt = _Pt0 - vZ * ( dMH / 2 ) ;
	Body bd( ptSt, vX, vY, vZ, U(46), dMW +U(2), U(1), -1, 0, -1 ) ;
	Body bdSide( ptSt + vY * dMW / 2, vX, vY, vZ, U(46), U(1), dMH + U(1), -1, 1, 1 ) ;
	Body bdFace( ptSt + vY * dMW / 2, vX, vY, vZ, U(1), U(45), dMH + U(1), -1, 1, 1 ) ;
	Body bdTop( ptSt + vY * dMW / 2 + vZ * (dMH + U(1)) + vX * dMF/2, vX, vY, vZ, dMF + U(2), U(45), U(1), 0, 1,1 ) ;
	
	Body bdSide1, bdFace1, bdFace2, bdFace3, bdTop1 ;
	bdSide1.copyPart( bdSide ) ;
	bdFace1.copyPart( bdFace ) ;
	bdFace2.copyPart( bdFace ) ;
	bdFace3.copyPart( bdFace ) ;
	bdTop1.copyPart( bdTop ) ;
	
	bdSide1.transformBy( -vY * (dMW + U(1)) ) ;
	bdFace1.transformBy( -vY *  (dMW + U(46)  ) ) ;
	bdTop1.transformBy( -vY * (dMW + U( 46) ) ) ;
	bdFace2.transformBy( -vY *  (dMW + U(46) ) + vX * (dMF + U(1) ) ) ;
	bdFace3.transformBy(  vX * (dMF + U(1) ) ) ;
	
	bd.addPart( bdSide ) ;
	bd.addPart( bdSide1) ;
	bd.addPart( bdFace ) ;
	bd.addPart( bdFace1 ) ;
	bd.addPart( bdTop ) ;
	bd.addPart( bdTop1 ) ;
	bd.addPart( bdFace2 ) ;
	bd.addPart( bdFace3 ) ;
	
	if (stInvert=="")
{
	Display dp2(7);
	dp2.draw( bd ) ;
	dp2.showInDxa(1);
		
	dp2.textHeight(1);
	dp2.draw("(U)", _Pt0, -vY, -vX, 0, 2, _kModel); // draw a string with default text style with lower left corner at pnt1
}
else if (stInvert=="Inverted")
{ 
	Display dp1(1);
	dp1.showInDxa(1);
	dp1.draw( bd ) ;
	dp1.textHeight(2);
	dp1.draw(stInvert, ptSt, -vX, -vY, 1.1, -2.2, _kModel); // draw a string with default text style with lower left corner at pnt1
	dp1.textHeight(1);
	dp1.draw("(U)", _Pt0, -vY, -vX, 0, 2, _kModel); // draw a string with default text style with lower left corner at pnt1
}

	
}

if ( stType == "Mini Hanger" ) {
	Point3d ptSt = _Pt0 - vZ * ( dMH / 2 ) ;
	ptSt.vis(4) ;
	Body bd( ptSt, vX, vY, vZ, U(46), dMW +U(2), U(1), -1, 0, -1 ) ;
	Body bdSide( ptSt + vY * dMW / 2, vX, vY, vZ, U(46), U(1), U(55), -1, 1, 1 ) ;
	Body bdFace( ptSt + vY * dMW / 2, vX, vY, vZ, U(1), U(45), U(55), -1, 1, 1 ) ;
	
	Body bdSide1, bdFace1 ;
	bdSide1.copyPart( bdSide ) ;
	bdFace1.copyPart( bdFace ) ;
	
	bdSide1.transformBy( -vY * (dMW + U(1) ) );
	bdFace1.transformBy(  -vY * (dMW + U(45) ) );
	
	bd.addPart( bdSide ) ;
	bd.addPart( bdFace ) ;
	bd.addPart( bdSide1 ) ;
	bd.addPart( bdFace1 ) ;
	
	if (stInvert=="")
{
	Display dp2(7);
	dp2.showInDxa(1);
	dp2.draw( bd ) ;
		
	dp2.textHeight(1);
	dp2.draw("(M)", _Pt0, -vY, -vX, 0, 2, _kModel); // draw a string with default text style with lower left corner at pnt1
}
else if (stInvert=="Inverted")
{ 
	Display dp1(1);
	dp1.showInDxa(1);
	dp1.draw( bd ) ;
	dp1.textHeight(2);
	dp1.draw(stInvert, ptSt, -vX, -vY, 1.1, -2.2, _kModel); // draw a string with default text style with lower left corner at pnt1
	dp1.textHeight(1);
	dp1.draw("(M)", _Pt0, -vY, -vX, 0, 2, _kModel); // draw a string with default text style with lower left corner at pnt1
}

}

if ( stType == "Concealed" ) {
	Point3d ptSt = _Pt0 - vZ * ( dMH / 2 ) ;
	ptSt.vis(4) ;
	Body bd( ptSt, vX, vY, vZ, U(46), dMW +U(2), U(1), -1, 0, -1 ) ;
	Body bdSide( ptSt + vY * dMW / 2, vX, vY, vZ, U(46), U(1), U(55), -1, 1, 1 ) ;
	Body bdFace( ptSt + vY * dMW / 2, vX, vY, vZ, U(1), U(45), U(55), -1, 1, 1 ) ;
	
	Body bdSide1, bdFace1 ;
	bdSide1.copyPart( bdSide ) ;
	bdFace1.copyPart( bdFace ) ;
	
	bdSide1.transformBy( -vY * (dMW + U(1) ) );
	bdFace1.transformBy(  -vY * (dMW + U(45) ) );
	
	bd.addPart( bdSide ) ;
	bd.addPart( bdFace ) ;
	bd.addPart( bdSide1 ) ;
	bd.addPart( bdFace1 ) ;
	
	if (stInvert=="")
{
	Display dp2(7);
	dp2.showInDxa(1);
	//dp2.draw( bd ) ;
		
	dp2.textHeight(1);
	dp2.draw("(C)", _Pt0, -vY, -vX, 0, 2, _kModel); // draw a string with default text style with lower left corner at pnt1
}
else if (stInvert=="Inverted")
{ 
	Display dp1(1);
	dp1.showInDxa(1);
	dp1.draw( bd ) ;
	dp1.textHeight(2);
	dp1.draw(stInvert, ptSt, -vX, -vY, 1.1, -2.2, _kModel); // draw a string with default text style with lower left corner at pnt1
	dp1.textHeight(1);
	dp1.draw("(C)", _Pt0, -vY, -vX, 0, 2, _kModel); // draw a string with default text style with lower left corner at pnt1
}

}

if ( stType == "Face Hanger" ) {
	Point3d ptSt = _Pt0 - vZ * ( dMH / 2 ) ;
	Body bd( ptSt, vX, vY, vZ, U(75), dMW +U(2), U(1), -1, 0, -1 ) ;
	ptSt =  ptSt + vY * ( dMW/2 )  ; 
	PLine plSide( vY ) ;
	Point3d pt  = ptSt ;
	
	plSide.addVertex( ptSt ) ;
	
	pt = pt + vZ * dMH  ;
	plSide.addVertex( pt ) ;
	pt = pt - vX * U(25)  ;
	plSide.addVertex( pt ) ;
	pt = pt -vZ * dMH * .666  ;
	plSide.addVertex( pt ) ;
	pt =pt -vX * U(50) - vZ * U(50) ;
	plSide.addVertex( pt ) ;
	pt = pt -vZ * (dMH * .333 - U(50) ) ;
	plSide.addVertex( pt ) ;
	plSide.addVertex( ptSt ) ;
	
	Body bdSide ( plSide, vY*dHangThick ) ;
	Body bdSide1;
	bdSide1.copyPart( bdSide ) ;
	bdSide1.transformBy( -vY * (dMW + U(1) ) ) ;
	
	PLine plFace( vX ) ;
	ptSt  = ptSt + vZ * dMH ;
	plFace.addVertex( ptSt ) ;
	pt = ptSt + vY * U(50) ;
	plFace.addVertex( pt ) ;
	pt = pt - vZ * (dMH * .666 ) ;
	plFace.addVertex( pt ) ;
	pt = pt - vY * U(50) - vZ * U(25) ;
	plFace.addVertex( pt ) ;
	plFace.addVertex( ptSt ) ;
	Body bdFace( plFace, -vX*dHangThick ) ;
	
	Body bdFace1 ;
	bdFace1.copyPart( bdFace ) ;
	CoordSys cs ;
	cs.setToMirroring( Plane( _Pt0, vY ) ) ;
	bdFace1.transformBy( cs ) ;
	 
	bd.addPart ( bdSide ) ;
	bd.addPart ( bdSide1 ) ;
	bd.addPart ( bdFace ) ;
	bd.addPart ( bdFace1 ) ;
	
	if (stInvert=="")
{
	Display dp2(7);
	dp2.showInDxa(1);
	dp2.draw( bd ) ;
		
	dp2.textHeight(1);
	dp2.draw("(F)", _Pt0, vY, -vX, 0, 2, _kModel); // draw a string with default text style with lower left corner at pnt1
}
else if (stInvert=="Inverted")
{ 
	Display dp1(1);
	dp1.showInDxa(1);
	dp1.draw( bd ) ;
	dp1.textHeight(2);
	dp1.draw(stInvert, ptSt, -vX, -vY, 1.1, -1.4, _kModel); // draw a string with default text style with lower left corner at pnt1
	dp1.textHeight(1);
	dp1.draw("(F)", _Pt0, vY, -vX, 0, 2, _kModel); // draw a string with default text style with lower left corner at pnt1
}
		
}

if ( stType == "Top Fix" ) {
	
	Point3d ptSt = _Pt0 - vZ * ( dMH / 2 ) ;
	Body bd( ptSt, vX, vY, vZ, U(75), dMW +U(2), U(1), -1, 0, -1 ) ;
	
	ptSt =  ptSt + vY * ( dMW/2 )  ; 
	
	PLine plSide( vY ) ;
	Point3d pt  = ptSt ;	
	
	pt = pt + vZ * dMH ;
	plSide.addVertex( pt ) ;
	pt = pt - vX * U(35) - vZ * U(35) ;
	plSide.addVertex( pt ) ;
	pt = pt - vZ * dMH / 2 ;
	plSide.addVertex( pt ) ;
	pt = pt - vX * U(35) - vZ * U(35) ; 
	plSide.addVertex( pt ) ;
	pt = pt - vZ * ( dMH / 2 - U(70) ) ;
	plSide.addVertex( pt ) ;
	plSide.addVertex( ptSt ) ;
	
	Body bdSide( plSide, vY*dHangThick ) ;
	
	ptSt = ptSt + vZ * dMH ;
	pt = ptSt ;
	PLine plFace( vX ) ;
	plFace.addVertex( pt ) ;
	
	pt = pt + vY * U(50) ;
	plFace.addVertex( pt ) ;
	pt = pt - vY * U(20) - vZ * U(20) ;
	plFace.addVertex( pt ) ;
	pt = pt - vZ * dMH/2 ;
	plFace.addVertex( pt ) ;
	pt = pt - vY * U(30) - vZ * U(30) ;
	plFace.addVertex( pt ) ;
	plFace.addVertex( ptSt ) ;
	
	Body bdFace( plFace, -vX*dHangThick ) ;
	Body bdTop( ptSt, vX, vY, vZ, U(30), U(50), U(1), 1, 1, 1 ) ;
	
	bdSide.addPart( bdFace ) ;
	bdSide.addPart( bdTop ) ;
	
	CoordSys cs ;
	cs.setToMirroring( Plane( _Pt0, vY ) ) ;
	Body bdSide1 ;
	bdSide1.copyPart( bdSide ) ;
	bdSide1.transformBy( cs ) ;
	
	bd.addPart( bdSide ) ;
	bd.addPart( bdSide1 ) ;
	
	if (stInvert=="")
{
	Display dp2(7);
	dp2.showInDxa(1);
	dp2.draw( bd ) ;
		
	dp2.textHeight(1);
	dp2.draw("(T)", _Pt0, -vY, -vX, 0, 2, _kModel); // draw a string with default text style with lower left corner at pnt1
}
else if (stInvert=="Inverted")
{ 
	Display dp1(1);
	dp1.showInDxa(1);
	dp1.draw( bd ) ;
	dp1.textHeight(2);
	dp1.draw(stInvert, ptSt, -vX, -vY, 1.1, -1.4, _kModel); // draw a string with default text style with lower left corner at pnt1
	dp1.textHeight(1);
	dp1.draw("(T)", _Pt0, -vY, -vX, 0, 2, _kModel); // draw a string with default text style with lower left corner at pnt1
}
}


//pdNum.set( _ThisInst.posnum()) ;
//pdNum.setReadOnly( 1 ) ;
if (el.bIsValid())
{
	int mountingSide = 0;
	if (vX.dotProduct(el.coordSys().vecZ()) < -0.1)
	{
		mountingSide = 1;
	}
	else if (vX.dotProduct(el.coordSys().vecZ()) > 0.1)
	{
		mountingSide = - 1;
	}
		
	Map dimInfo;
	dimInfo.setInt("ZoneIndex", mountingSide);
	_Map.setMap("DimInfo", dimInfo);
}

String stArticleNumber = scriptName();
String st1 = (String)stType ;
String st2 = (String)stCode + stCode2 ;
String st3 = (String)stModel ;
String st4 = (String)stInvert ;
String st5 = (String)psFixingNotes ;
String st6 = (String)psFixingQTY ;
String st7 = (String)psFixingNotes + psFixingOther;

String stCompare = st1 + st2 + st3 + st4 + st5 + st6;
setCompareKey(stCompare) ;

//For Excel
//Hardware hw( st2, "", stModel, 0, 0, 0, "" ) ;

//Declare Export fields for Access
model( stModel ) ;
dxaout( "Code", st2 ) ;


//Create Map for hsbBOM
Map TSLBOM ;
TSLBOM.appendString( "Type", stType ) ;
TSLBOM.appendString( "Manufacturer", stModel ) ;
TSLBOM.appendString( "Name", st2 +" "+ stInvert + "- ("+psFixingQTY+") " + psFixingNotes +psFixingOther ) ;
TSLBOM.appendString( "Responsibility", psShopInstall ) ;
TSLBOM.appendString( "Notes", psNotes ) ;
//TSLBOM.appendString( "Fixing Notes", psFixingNotes ) ;
//TSLBOM.appendString( "Position", stInvert ) ;
TSLBOM.appendInt( "Qty", 1 ) ;

_Map.setPoint3d( "ptCenter", _Pt0 ) ;
_Map.setMap( "TSLBOM", TSLBOM ) ;


//__also save to HardwareComp for Excel exporter if needed
HardWrComp hwc(stArticleNumber, 1);
hwc.setManufacturer(stModel);
hwc.setName(st7);
hwc.setModel(st2);
hwc.setCategory(stType);
hwc.setGroup(psShopInstall);
hwc.setNotes(psNotes);
hwc.setQuantity(1);
hwc.setDescription(psFixingQTY);

//hwc.setMaterial(pdLength); //use for the straps


HardWrComp hwcStored[] = _ThisInst.hardWrComps();
HardWrComp hwcNew[0];
hwcNew.append(hwc);

for(int i=0;i<hwcStored.length();i++)
{
	hwc = hwcStored[i];
	if (hwc.articleNumber() == stArticleNumber) continue;
	hwcNew.append(hwc);
}
_ThisInst.setHardWrComps(hwcNew);


//_________Salut..................

/*
			sList[0] = tsl0.posnum();
			sList[1] = mapSub.getString("Name");
			sList[2] = mapSub.getInt("Qty") * nPcsList[i];
			if ( mapSub.getDouble("Length")!=0)
				sList[3] = mapSub.getDouble("Length");
			if ( mapSub.getDouble("Width")!=0)					
				sList[4] = mapSub.getDouble("Width");
			if ( mapSub.getDouble("Height")!=0)						
			sList[5] = mapSub.getDouble("Height");
			sList[6] = mapSub.getString("Mat");
			sList[7] = mapSub.getString("Grade");
			sList[8] = mapSub.getString("Info");
			sList[10] = mapSub.getString("Profile");
			sList[13] = mapSub.getString("Type");


























#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`8`!@``#_VP!#``,"`@,"`@,#`P,$`P,$!0@%!00$
M!0H'!P8(#`H,#`L*"PL-#A(0#0X1#@L+$!80$1,4%145#`\7&!84&!(4%13_
MVP!#`0,$!`4$!0D%!0D4#0L-%!04%!04%!04%!04%!04%!04%!04%!04%!04
M%!04%!04%!04%!04%!04%!04%!04%!3_P``1"`,@`R`#`2(``A$!`Q$!_\0`
M'P```04!`0$!`0$```````````$"`P0%!@<("0H+_\0`M1```@$#`P($`P4%
M!`0```%]`0(#``01!1(A,4$&$U%A!R)Q%#*!D:$((T*QP152T?`D,V)R@@D*
M%A<8&1HE)B<H*2HT-38W.#DZ0T1%1D=(24I35%565UA96F-D969G:&EJ<W1U
M=G=X>7J#A(6&AXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&
MQ\C)RM+3U-76U]C9VN'BX^3EYN?HZ>KQ\O/T]?;W^/GZ_\0`'P$``P$!`0$!
M`0$!`0````````$"`P0%!@<("0H+_\0`M1$``@$"!`0#!`<%!`0``0)W``$"
M`Q$$!2$Q!A)!40=A<1,B,H$(%$*1H;'!"2,S4O`58G+1"A8D-.$E\1<8&1HF
M)R@I*C4V-S@Y.D-$149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@H.$
MA8:'B(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4
MU=;7V-G:XN/DY>;GZ.GJ\O/T]?;W^/GZ_]H`#`,!``(1`Q$`/P#]4*7\:2B@
M!?QHYH'W324`%%%%`!3Z;^%)0`44OX4E`!12_A24`*M)2K0!0`E%+_#1^%`!
MS244OX4`'XT<TE*M`"4OXTE+]V@!*5J2B@`I?QHVT#F@!***7\*`$HI?PH^[
M0`E%+^%'X4`)2_C24OX4`)12_A1^%`"4444`%%+^%)0`4O-'X4;:`$HI?PH_
M"@!**7\*/PH`2BBE_"@`YHYI**`"BE_"DH`7\:.:2B@`I?QH_"C\*`#FDHI?
MPH`.:2E_"DH`7\:2BE_"@`YI**7\*`#FCFDI?PH`.:.:/PI*`%YHYI*7\*`#
MFCFDHH`7FCFDJGJ&H6VEV-Q=WMQ':6L"-)-/.X2.-`,EF8\``=2:`+?&*.<5
M\K>,OVP[KQ5)/I/P8TR#Q&58QS>,M6#QZ+;D<'R0,/>,,'_5[8^G[SM6+X3_
M`&E?B+\*I%@^)-B/B'X;SEO$WANR$.H68[F>Q4D2H,_?@.X`<QD\UYLLPPL*
MJHRJ)2['='`XB5/VJ@^4^Q>1WI*YGP#\1_#/Q2\-P:]X2URRU_2)^%NK*4.`
MW=&'5&'=6`([@5T^WWKT=SA$I>:.G:C^*F`<TE+MH_"@`YHYH_BHVT`)2\TE
M%`"\T<TE%`"\T<T?A24`+S1S1^%)0`O-'-)2_A0`<T<T?A1_%0`<T<TE+MH`
M.:.:2EZ]J`#\*=3=M&V@!*7\*2B@!]%,HH`?13**`'TREVT;:`'4REVT;:`#
M^*G4W^*C;0`;J2EVT;:`#^&G4W;1MH`.G:DI=M&V@`_"AJ4#%)MH`=3=U&VE
M(S0`GW:`:7'.:3;0`;J2EVT;:`$I]-VT;:`$HI=M&V@!**7;1MH`.G:C^*C;
M1MH`2E_"C;1MH`2BEVT;:`$I?PHVT;:`$HI=M&V@`Z=J2EVT;:`$HI=M&V@!
M**7;1B@!**7;24`%%+MH_"@!***7;0`E%+MHVT`#4E+^=)0`JTE%+^=`#J*9
M10`[\*.*3\Z2@!WX4?A3:7;0`OX4M-_.C\Z`&^E(&Z\8KS7XO_'WP5\%+2W_
M`.$CU)GU:\R+#0=.C-SJ-^WI#;I\S#/!8X0?Q,*^;/%OCSXG?'??%J]U-\,_
M!<G']@Z-=9U:\3TNKQ.(01UC@YY(,AZ5YV*S##X*'-6E;LNK]$=N%P=?%RY:
M<;^?1'L_Q8_:T\-^!=8N?"_ABRF^(7CF'Y9-%T>51%9'UO+DYCMQ_LG+GLAK
MP'Q!X?\`%/QFO([_`.+&M1:U:(XEM_".E!H=$M2#D%T)W7;C^]-E>N$6MSPM
MX3T7P3HT.E:#IMMI.G1<K!:H%7/=CW9CW8Y)[FM;/O7YSF'$5?%7A0]R/XOU
M?0^XP62TL/:=7WI?@OD,A@CMH8X88UBBC4*D:`!5`Z`#L*?^%&ZC=7R7-*_,
M?1>1QM]\.WTWQ)+XI\%:S=^`_%[X,FIZ4%,-YCHMW;-^[N%_WAN'\++7J/@G
M]L:7PS-!I/QFTJW\*3.PBA\6Z:6DT.Y8\#S&.7LV/I+E/20U@;JCN+>*\MY(
M)XTFAD4H\<BAE93P00>"#Z5]'E^>XG!6A)\\.SZ>C/$QF4T,5>27++NOU1]>
MV-Y;ZA9PW5M/'<6TRAXIHG#)(I&0RD<$$<Y%6SFO@GP[H?BSX+W3WOPIUJ/3
M+%G,D_@[5MTNC7!)R?*`^>T8\_-%\N>J&OH#X3?M9>&?'VL6_ACQ%:W'P_\`
M'4@PFA:TZ[+LCJ;.X'[NY7V4AQW1:_2<#FF'QR_=RL^SW/AL7EU?"/WUIW6Q
M[S2=*;17L'F#OPI:92[?>@!?PI:;S1MH`=13**`'TW\*-M'YT`+Q1^%-I?SH
M`7\*6F4OYT`.I/PIM%`"_A2_A2?G1^=`"_A1^%)MH_.@`_.DI]-XH`2BGTR@
M`HI]%`#****`"BE_.C\Z`$HHHH`7^*A:/XJ%H`_-O]L[XY?$#P3^T)X@TC0?
M&&KZ3ID,-JT=I:73)&I:WC9B`/4DG\:\0_X:=^+/_10O$'_@:_\`C7;_`+>W
M_)SWB;_KA9_^DT=?/5?NF683#RP-&4J<6W&/1=C\/S+%8B.-K1C4:2E+J^Y[
M_P#![]KCQ]X>^*'AJ^\2^,]5U/P^EZB:A;WMR\D7D/\`([E>Y56+CW45^LE?
M@Y7Z^?L@?$K_`(6A\`O#5]-+YNHZ=%_95Z2S,WFP@*&8GDLT?EN3ZN:^2XKR
M^%.%/$THI+9V7S7Z_@?5\*X^=2=3#59-O=7?R?Z'L]%%%?G!^BA7S'^WE\<-
M4^$?PZTFP\.:E)I?B'6KS"7$.-\=O$`TA4]B6:)>G(9J^G*_*']NKXE#X@_'
M_5K6WF\W3O#Z+I,.T\;T),QQZ^8SK]$%?3<.X)8S'1YU>,=7^GXGS7$&,>#P
M,N1VE+1?K^!R7_#5WQ>_Z'_6?^_P_P`*/^&KOB]_T/\`K/\`W^'^%>3T5^O_
M`%'"_P#/J/\`X"O\C\D^O8K_`)^R^]_YG[&_LL^)M4\8_`'P?K.M7TVI:I=6
M\C3W4YR\A$TB@D_0`?A7,_MO>,-;\"_`6^U7P_JEUH^I)?6T:W5G(8Y`K/@C
M([&M?]CM0G[-'@,*,#[&Y_.:0TS]KGX7Z]\7_@S=^'/#<,,^J27=O,J3RB)=
MJ-EOF/%?C,/94\W_`'EE!5'>^UN;\C]BE[6IE/N7<W36V]^7\S\TO^&G?BS_
M`-%"\0?^!K_XU]X?\$_?B)XF^(WPY\1W?B?6[S7+JVU00Q37DF]D3R4.W/ID
MD_C7RE_P[[^,7_0*TW_P91U]C?L2_!/Q3\#_``+K^E^*K:WMKN\U+[3$MO.L
MH*>4BY)'3D&OL<^KY;4P,HX9P<KK:U]_(^0R*CF-/&Q>(4U&SWO;;S/C[X_?
MM)?$_P`-?&SQMI6E^-=5LM.L]6N(;>VBE`2-%<@*..@%<#_PU=\7O^A_UG_O
M\/\`"O6OCI^QY\7O&/QB\9:YH_A'[9I>H:I/<VUQ_:5FGF1LY*MM:8,..Q`-
M>?WW[$GQITVQN+NY\&>7;V\;2R/_`&K9':J@DG`FR>!VKVL+4RGV%-2E3O9?
MRWO8\7%4\V]M4<8U+7?\UK7,7_AJ[XO?]#_K/_?X?X4?\-7?%[_H?]9_[_#_
M``KR>NF^'?PU\1_%;Q(N@^%M._M35FB>86_GQP_(OWCND95XSZU[$\)@J<7.
M=.*2ZM(\B&*QE22A"I)M]$V=E_PU=\7O^A_UG_O\/\*^Q?\`@GG\5_%_Q._X
M3_\`X2KQ!>:[]A_L_P"S?:W#>5O^T[\<=]B_D*^6_P#AA?XW_P#0D_\`E6L?
M_C]?7O[!OP.\9_!?3_&:^,=#&C3ZC+:&W_TJ"<R+&)=W,3MC!<=<=>.]?)YY
M4RUY?46'<'/2W+RW^)=M=CZS)*>9+'TWB%-1UO?FML^^FY]6T445^4GZD%%%
M%`!1110`5\&_MY?';Q]\+_B]I&E>%O$UWHNGS:%#<R6]N$*M*;BX4MRIYPBC
M\*^\J_-'_@I?_P`EVT+_`+%N#_TJNJ^IX:I4ZV8*-2*:L]U<^7XCJSHX!RIR
M:=UMH>5_\-??&+_H?=2_[YB_^(K]6OA;JEUK7PR\(ZC?3-<WMWH]G<3S-UDD
M>%&9C[DDFOQ$K]LO@S_R1_P+_P!@*Q_])TKZ#BS#T:%*DZ4%&[>R2Z'@\*XB
MM6JU55FY62W;9V-%%%?FQ^C!7/\`Q"\3/X+\`^)?$,4`N9-)TRYOU@8D"0Q1
M,X4X]=N/QKH*AO+.WU*SGM+N".YM;B-HI89E#)(C##*P/!!!((/K5P:4DY*Z
M(FFXM1=F?(?C*;7-#\9S:#<ZE<>(_$+IIVR>1-2CEOKNY,ADC@N8+J.#3T58
MF*+L/"G.\@D_0WPCUK4]0TW7](U>[_M*]\/:O-I7]I%E+W<02.:)WVJJB01S
M(CX&-Z,>,X''7W[.^H+INH:-IWB>UCT2\BM8`]_IDL^I6T=L=UL(KJ.YB`:$
MG*.T;.,`LSD9KT[P7X-T_P`!^'XM)TXS2H))+B>ZNI/,GNIY'+RS2M_$[NS,
M<``9P```![>,Q-"K148N[]+=%Z6ZZ*_KHDO%P>'K4JSE)67K?J_6_373TU;>
MY112_P`5>">Z)2_=I*7\Z`$I?X:%I*`"BBE_.@!****`"BBB@!?SH_.E:D_A
MH`2E_.G44`1]?>EJK/<):PR33R+##&I=Y'8!54#)))Z`>M?-/CS]LA-8N[G1
M/@YI</C;48W,,_B2Z=H]!LF'!_>K\UTP_N0Y'JZUSUJU/#P<ZDDDNK-:=*=:
M2A35V^Q[[XW\=:!\-?#ESKOBG6;+0-&MAF6\OIA%&#V`SU8]E&23P`:^7O%W
M[3'CCXM;K+X9V$G@?PR_#>+]?M,W]ROK9V3_`'`>TMQZY$9ZUQD/P_GU[Q%!
MXI\?ZW<>/?%4)+6]UJ"!+33R>UG:C]W".GS<N<<N:[/BOA,PXE>M/"*W]Y_H
MC['!9"M)XE_)?J<OX1^'.C^#[J[U"$7&IZ_?<WVO:K.UUJ%X?629N<>BC"CL
M!74\TG%'%?!U*TZTW.I)MOJSZZ%*%**A!62["\T<TG%+S6)H)Q2\TG%'%`"\
MTG%'%'%`"\UC>*O".B^-M'ETK7M,M]5L)""8;E-P5AT93U5AV8$$=C6SS2<5
M<:DJ;4H.S1+BI*TE=&)X2^('Q-^!6R+3;J?XH>"X^#HNKW(&L62#M;7;\3@=
MHY_FX`$G:OI;X0_'[P9\;+.X;PWJ3?VG9X%]H=_&;;4;%O[LUN^&7G@,,J>S
M&O!,YXKEO%WPWT?Q?>6FI/\`:=*\06/-CK^D3M:ZA:'_`*9S+SCU1LJ>ZFOM
M<OXDJ4[4\2N:/?JO\SY?&Y)3JWG0?*^W3_@'W;17Q)X=_;-UKX,^+-`\&?%>
M[L_%5MJ\\=KI_B+2`D6H(78(C7MD#C;N('G0X7.,H":^W`>M?HM"O3Q%-5*;
MNF?#UJ,Z,W":LT'YTE/IE=!B+]VC\Z7:*-HH`3\Z/SI6IM`"_G1^=.I%H`3\
MZ2G;13:`%_.DHI]`#?SH_.G4W;0`E%/IE`"Y]Z/QIU)D4`)NHW4?C24`*U&Z
MDHH`**7=2Y%`#:7\:2B@`HI=U.H`;_%0M.IJT`?DQ^W2Q;]J;QJ"20!8@>W^
M@P5X+7O/[='_`"=/XV_[<?\`TAMZ\&K^@,L_W&A_@C^2/P/,O]^K_P".7YLZ
MGXI>`[KX8?$3Q#X5NR[RZ5>R6ZRR)L,T8.8Y<9.`Z%6`ST85]2_\$U?B7_9'
MCC7O!%U-M@UBW%[9JS<?:(<[U4>K1DL?:&D_X*5?#,:/XZT'QM:PA8-9MS97
MC*N/](A`V,Q[EHR%'M#7RW\+?'ES\,?B)X=\56F]I-*O8[AHXVVF6,'$D><'
M`="R_1J\S3.\H\Y1_P#)E_P5]QZ>N2YMY1E_Y*_^`_O/VZHJMINHVNL:?:W]
ME/'=65U$L\$\3;DDC8!E93W!!!_&K-?B;NM&?M"=]4<A\7?B!!\*_AGXD\5W
M`C8:79O-%'+D++,?EBC)`R-TC(N>VZOQ1O+R?4;R>[NIGN+J>1I99I6+,[L<
MLQ)ZDDDYK]!?^"E_Q*_L[PKX<\#6LV)M2F.I7BJQ!\F/Y8U8=U9V8_6$5\`:
M/I%YX@U>QTO3K=KK4+Z>.VMX(_O22.P5%'N20/QK];X5PJP^#EB):.;_``7_
M``;GY1Q1BG7QD</':"_%_P!(U=9\&W>A^$?#NNW(*1:VURULI'WHH76/?^+^
M8O\`P"N>KZV_;X\$VGPXM?A1X8L=K6VE:)):B14V>:RNFZ0CL6;+'W8U\DU]
M/@,3]<P\:_25[>EW;\#YG'X;ZGB)4.L;7];*_P")^P'['O\`R;3X#_Z\F_\`
M1KUL_M"?&3_A0_PWN/%G]C_VYY-Q%!]C^T_9\[VQG?L?IZ8K&_8]_P"3:?`?
M_7DW_HUZX[_@H1_R;=J'_80M/_0Z_'%2A7SATJBO&51I_P#@1^ONK.AE"JTW
M:2IIK_P$\A_X>D?]4R_\K_\`]S5]'?LQ_M$?\-&>%M6UG_A'_P#A'OL%[]D\
MG[;]IW_(K[MWEIC[V,8/2OR`K]&_^"9/_)+?%G_89'_HB.OKL]R;`X/`RK4*
M=I)KJWU\V?)Y'G&.QF-C1KU+Q:?1+IY(^R*P_'/_`")/B#_L'W'_`*+:MRL/
MQS_R)/B#_L'W'_HMJ_-:?QQ]3]'J?!+T/PXKZ9_X)X_\G&VO_8,NOY+7S-7T
MS_P3Q_Y.-M?^P9=?R6OW?./^1?7_`,+/PS*?]_H_XD?J5117RC^VI^UD_P`(
M;,>$/"=S&?%][%ON;E?F.FPL/E..GFL.5!^Z/F(Y7/XC@\'5QU94**NW^'FS
M]JQF+I8&BZ]9Z+\?)'HGQS_:U\"?`II+'4;J35_$07<NC:=AY4R,J96)VQ@\
M'D[L$$*17QYXT_X*2?$36Y;B/P]I6C^&K-B#$QC:[N8QCD%W(C;)_P"F8[5\
MG7=Y/J%U-=74TES<S.TDLTSEWD=CEF9CR222236AX;\)ZWXRU(:?H.D7VM7S
M#<+;3[=YY,#J=J@G'O7ZS@^'<!@X<U9<\NK>WW;??<_*<7Q#CL9/EHOD71+?
M[]_NL>UK^WC\:U;)\60D?W3I5IC_`-%5Z9X#_P""F'BS3;J.+Q=X:TW6K+:J
MF;32]I<`YY<[BZ/QGY0$Y[BO";K]E3XNVFGB\?X?ZTT)_AB@\R3_`+]J2WZ5
MYGJFE7NAZA/8ZC9W%A?0-LEMKJ)HY(V]&5@"#]:[/[-RG&)QA3@_\-O_`&TY
M/[1S7"-2G.:_Q7_4_9'X-_M!^"OCIIK7'AC4]][$F^XTNZ`CN[<<#+)DY7)`
MW*67)QG/%>D5^&/A7Q5J_@CQ!9:YH.H3Z7JUD_F075NV&0XP1Z$$$@J<@@D$
M$$BOU<_93_:6L?VA/!K_`&D)9>+=,54U.R485\\+/%ZHV#D=58$'@JS?GV=Y
M!++E[>@^:G^*]?+S/O\`)<^CF#]A75JGX/\`X/D>Y5^:/_!2_P#Y+MH7_8MP
M?^E5U7Z75^:/_!2__DNVA?\`8MP?^E5U4<+?\C%>C+XG_P"1<_5'R57[9?!G
M_DC_`(%_[`5C_P"DZ5^)M?ME\&?^2/\`@7_L!6/_`*3I7T?&'\&CZO\`(^=X
M1_C5O1?F=C7R!\7O^"B>C?#KQ]J?AS1/"K>*H-.;R)]1&IBV1IQ]]$7RGW*I
M^7=D9(;`P`QZ?]MS]H__`(4WX('A_0[L1^,-<C98FC?$EE;'*O/QR&)!5#QS
MN(/R8K\M*\WA_(:>,IO$XN-XOX5JK^>GW+YGI9_GE3"5%AL)*TEN]';RU_$^
M\?\`AZ1_U3+_`,K_`/\`<U?8_P`+_%&N>-/!.G:WX@\-_P#")W]ZGG#2GNS<
M211GE#(?+3:Y')3&5R`><@?"O[!O[+W_``EVI6_Q(\46I.BV,V=(M)5XNYU/
M^N.>J(PX]7'HI!_16O+SZ&7X>K]6P5.S7Q.[?RU=O7[NYZ>13S#$4OK.,J73
MV5DOGHON^_L%(U+2-7RA]2-HHHH`***7/O0`E%+_``TE`"_Q4E%%`!12_C1^
ME`"44OXTE`"YHS2^]>>_%CXY>#O@KI<-YXJU=+2>Z)2RTRW4SWU])_<@MT!>
M1NG08&>2!S4N2BKL:BY.R._+'CBO$?BY^U5X7^&NJ2>&]*@N/&_CD+E?#6AE
M7D@ST:ZF)\NV3IS(02#\JM7BOB[XI?$[XY+);^9<_";P1)Q]CLIE;7KY/^FL
MZY2T4C'R1;GZCS!TJ'PCX+T/P'I8TW0--@TVTW%W$0RTKGJ\CG+.Q[LQ)/<U
M\CF'$5##7IT/>EWZ+YGTN"R2K7M.M[L?Q9E^*M/\8_'&;[1\4M8C?12P>+P3
MH;O'I<?.0+ESA[QA@??VQYZ1UU-G9V^G6D-K:016UM"H2.&%`B(HZ!0.`!Z"
MIMM&VOSG%X_$8Z?-5E?\EZ(^VP^%HX6/+3C;\WZL6DXI>:.:X#L$XHXI>:3;
M0`<4<4O-'-`"<4<4;:-M`"TG%+S2<4`'%'%1W%Q#9V\D\\J001*7>61@JHHY
M))/05Y9<?%S5?'UQ)8?#'2XM8B5C'+XGU+='I,!'7RR/FNF'I'A?5Q711P\Z
MUW'9;MZ)?,RE5C3TZOIU?R._\6>,M#\"Z-+JNOZI;Z581G!FN'V[F[*HZLQ[
M*H)/85YX=<\=?%CY-!MY_`'A=^NL:G`#JMTGK!;-D0`]GERW((0=:V?"?P9T
M_2=8B\0>([ZX\9>+%'RZMJBKMML]5MH!\D"_[HW>K&O0OK71ST</_#7-+N]O
MDNOJ_N,>6I5^/W5V6_S9XIX^^&>@?#WX;RG2K1GO[K6]&:\U2\D,][>-_:=K
M\TLS99OIG`[`5^E]?GS\=O\`DGH_[#.C_P#ISM:_0;/:OTCANI*KA92F[OF_
M1'PV>QC#$1C%65A=U&ZDI?QKZT^;#=1NI?QI:`&_C1NIU)^-`";J-U'XTOXT
M`)NHW4ZD_&@!-U&?>E_&EH`;NHS[TOXTV@!=U&ZG4R@`HI?QI*`"BBE_&@!*
M*=UI/RH`/QI*7\:=0`RBG9%)^-`"4^D_&D_*@`_BH6DIRT`?DM^W1_R=/XV_
M[<?_`$AMZ\&KWG]NC_DZ?QM_VX_^D-O7@U?T!EG^XT/\$?R1^!YE_OU?_'+\
MV?KW^V!\-?\`A:'P"\264,7FZCIT?]JV0`);S(0695`ZLT?F(!ZN*_(2OWCK
M\9/VB_AK_P`*E^-'BCPW%%Y5A#=&:Q4;B/LT@$D0!;EMJL%)]5-?%\(XRZJ8
M273WE^3_`$/L^+<)9T\7%;^Z_P`U^I^AO[!?Q,/C[X"Z?I]S,9=2\.2MI<N]
MLL80-T!QV41L$'_7(U]'5^8G_!.WXDGPC\:9O#D\I2Q\2VI@"]!]HB!DB)/^
M[YJCU+BONK]IKXF'X2_!'Q1K\,Y@U+[,;33V5PKBYE_=QLN0<E"QDQW$9KYS
M.<NE3S1T::_B--?]O?\`!N?19/F$:F6*M4?\--/_`+=_X%C\ROVK_B8/BI\=
M_$^K03B?3;:;^SK!D<.A@A^0,A'578/(/]^NZ_X)_P#PT'CCXZP:O<P"73O#
M4#:@V]`R&<_)`IST():0'UBKYHK]1?\`@GS\-1X+^!R:Y<0[-1\37#7C%EPP
MMTS'"I]N'<>TM??9U6CEF5.C3TNE!?K^%_F?!9/2EF6:*K4Z-S?Z?C8\2_X*
M??\`(Y>!O^O"X_\`1BU\3U]L?\%/O^1R\#?]>%Q_Z,6OB>NOA_\`Y%E'T?YL
MY<__`.1E6]5^2/V`_8]_Y-I\!_\`7DW_`*->N._X*$?\FW:A_P!A"T_]#KL?
MV/?^3:?`?_7DW_HUZX[_`(*$?\FW:A_V$+3_`-#K\RH?\CM?]?/_`&X_2J__
M`")'_P!>_P#VT_+"OT;_`."9/_)+?%G_`&&1_P"B(Z_.2OT;_P""9/\`R2WQ
M9_V&1_Z(CK]#XG_Y%L_5?F?G_#/_`",H^C_(^R*P_'/_`")/B#_L'W'_`*+:
MMRL/QS_R)/B#_L'W'_HMJ_&Z?QQ]3]@J?!+T/PXKZ9_X)X_\G&VO_8,NOY+7
MS-7TS_P3Q_Y.-M?^P9=?R6OW?./^1?7_`,+/PS*?]_H_XD?I=XX\66O@/P;K
MGB.]#-::5937DB*?F<(A;:/<XP/<U^*'C#Q9J7CKQ5JOB'5YOM&I:E</<SOV
MW,<X`[*.@'8`#M7ZF?MW:@;']F'Q6JLZ-<26<(*''6ZB)!]B%(_&OR;KY?A#
M#QC0J8CJW;Y))_K^!]/Q;B)2KT\/T2O\VVOT_$]`^!?P?U/XY?$C3O"VG,8(
MY<S7EYL++:VZD;Y"/Q"@'`+,HR,YK]=?AC\*O#/P?\+P:#X7TV.QM(P#++@&
M:Y?&#)*^,NQ]>@Z````?DK\$_P!H#Q+\`[S5;OPS;:7)=:E''%+/J%J971$+
M':A#`J"2"1WVKZ5ZQ_P\:^+/_//P_P#^`#__`!RNC/<MS',JBA2:5-=+[ON_
MT,,CS'+LMIN=5-U'UMLNR_4_4"O+/C]^SSX9^/WA6:PU6WCM=9B0_P!GZS&@
M\^U?J`3_`!QD_>0\'.1A@&'PE_P\:^+/_//P_P#^`#__`!RC_AXU\6?^>?A_
M_P``'_\`CE?-T>&\TP]15:4DI+K?_@'T5;B/*\13=*JFXOI;_@GSMXT\(:GX
M!\5ZKX=UF#[-J>FW#6\\?49!^\I[J1@@]P0:Z_\`9W^*UQ\&?BYH/B-)FCL%
MF%OJ**3B2U<@2`@=<##@?WD6L?XL?%/5OC)XRG\3ZY;V,&JSQ1Q3-8Q&-9-@
MVJS`L?FVA5^BBN.K]0]F\1A_9XE:R5I+IMK8_,O:+#XCVF'>D7=/KOI<_>)6
M#J&4AE(R".0:_-+_`(*7_P#)=M"_[%N#_P!*KJOOCX(:K/KGP9\":A=.9+JZ
MT*QEE<]6<P(6/XG-?`__``4O_P"2[:%_V+<'_I5=5^5<-P=/->1]%)'ZEQ'-
M5,KYUU<6?)5?L)I_Q,TCX0_LQ^&O%.M28M++P]8E(5.'N)3;H$B3_:8X'MR3
MP#7X]U['\?/C]=?%;2_!_ANR,UOX:\-:5:VD<+G'VBZ6!$EG8#W!5,YPH)X+
ML*^\SC+99G.A3?PIMR]-/S/A<HS)9;"M47Q-)1]?^`<%\2OB'J_Q6\<:MXIU
MR59-0U"7S&6,$1Q*.$C0$\*J@*,DG`Y).37J/[)?[-=W\?O&PEOHY(/!^ENK
MZE=`E?./46Z'^\W<C[J\]2H/F?PK^'MW\5OB%H?A2RNH+*XU.X$(N+E@$C7!
M9FY(W$*#A1RQP!UK]C?A?\,]#^$/@G3O#'AZV\BQM$^:1L&2XD/WY9#W=CR>
MPX````''GN:1RN@L-A])M:?W5M?_`".S(\KEFE=XC$:P3U_O/>W^9T6FZ;:Z
M/I]K86%M%9V5K$L$%O`@2.*-0`JJHX`````]*LT45^/-MN[/UU::(*1J6D-(
M8GXTE._&DYH`/QI*7/O1^-`!_GI24OXT?C0`E%+^(H_&@`_STI*7FF-((U+,
MP50,DGH!0`O>L7Q1XNT;P/H-WK7B+5;/1-(M4WSWM],L,,8]V8@?XUX'\1/V
MQK&2^NO#_P`*M+C^(7B"!S%<:IYQBT/3GZ'SKH`^:P[Q0AFZ@E*\>F\"ZAXV
MU^V\2?$O7)/'.OV[^;:V\\?E:7IK?].MH"54CIYC[Y#C[U>%CLWPV`34GS2[
M+?Y]CU\'EE?%ZQ5H]W^AW?B_]JKQ;\4=]C\)M-/A_07X;QQXBM"&E7^]8V3X
M9^.1)-M7T1Q7&^%_AOIGAO5;G6[B:\\0>*KP8O/$6M3&YOIQ_=WGA$](T"H.
MPKJR0`23@"O/)OBE>>+]4N-$^&>C_P#"9ZK"_E7.I&3RM(L&[^=<X(=A_P`\
MX@[^NWK7P=3'8_.JGLZ*=NRV^;/L*>$P65PYZCU[O?Y(]$YHKE$_9J\27UH=
M6U#XG:U%XV^]#<V$:II-N.\(L6RLD9XRSL9#@$.O2L*Y^(>N?#.ZCT_XJ:1'
MH<3N(X/%6G%I=&N2>!O<_-:L?[LOR^CM2QG#>,PU-5;*:ZVU:^74,+GF%KS=
M._*^E^O^1Z1S1S4<,\=Q#'-#(LL4BADD1LJP/(((ZBG[J^4^'<^A\Q:.:.:.
M:`"CFDW4O-`";J/X:-U+S0`<T<TFZN6\=?$[0/A]%;KJMV[ZA=G;9Z791FXO
M;QO[L4*Y9OKC`[D5K3ISK2Y8*[)E*,%S2=D=3NKSWQ9\9;#2]8E\/^&["?QE
MXK3A]*TUALM<]&NIS\D"_P"\=Q[*:QO[!\=?%;Y]?N9O`/AA^FBZ9.#JETGI
M<7*\0@]TARW."_:O0O"?@_1/`NC1:3H&F6VDZ?'R(+9-H)[LQZLQ[L22>YKL
MY*.'_B/FEV6WS?7T7WG/S5*OP+E7=[_)?J<#;_"/5/'5Q'J'Q.U2+68U821>
M&=.W1Z3;D=/,!^:Z8>LGR^B"O5+>WBM+>."")(88U")'&H544<``#@"I.:3[
MU<U7$3K64MELEHEZ(UA2C3]7UZOYBT4<TGXUSFIY[\>/^2>K_P!AK1O_`$YV
MM?H-7Y\_'C_DGJ_]AK1O_3G:U^@U?J?"_P#N<O\`$_R1^?Y__O$?0=1^-)^-
M+^-?9'RX;12TRE_&@!****`'TRE_&E_&@!:*910`^F4[\:;0`O\`#24OXTOX
MT`-I?\]*7\:3\:`$HHHH`7;1MHVTE`!1110`44JTE`!112_>H`2E_*DHH`7;
M3J;_`!4+0!^2_P"W1_R=/XV_[<?_`$AMZ\&KWG]NC_DZ?QM_VX_^D-O7@U?T
M!EG^XT/\$?R1^!YE_OU?_'+\V?O'7PC_`,%-/AKNA\+>/;:+E2='O6'H=TL!
MQ_W^!/NH]*^[J\^^/WPW'Q:^#_BCPNJ;[N\M&>S^8+_I,9$D.6(X!=5!/H37
MXME.+^HXVG6;TO9^CT?^9^S9KA/KN#J45O:Z]5JO\C\;_#7B"]\)^(M+US3G
M6+4--NHKRV=E#!9(W#H2#U&5'%?77_!0#XZ6?Q!T?X?:+HTS?V=>6$?B*>,D
M$@S)M@1L'`=5\W(_VQ7QGTX/!I\DSS%2[%BJA1GL!P!7[76P-.OB:6)EO"]O
MG_D?C%'&U*&'JX:.T[7^7^9M^`?!]Y\0O&VA>&K#Y;O5KV*S2386$>]@"[`<
M[5!+'T"DU^V^A:+9^&]$T_2-.A^SZ?86\=K;PY)V1HH5%R>3@`"OSI_X)M_#
M7_A(/B=JWC"YBW6OA^U\FW9@1_I,X*Y'8XB$H(_VUK])*_-^+,9[7%1PT7I!
M:^K_`.!8_1N%<)[+#2Q$EK-Z>B_X-S\]/^"GW_(Y>!O^O"X_]&+7Q/7VC_P4
MZ8_\+`\&+D[1I<I`[?ZW_P"L*^+J^YR#_D64?1_FSXC/O^1E6]5^2/V`_8]_
MY-I\!_\`7DW_`*->N._X*$?\FW:A_P!A"T_]#KL?V/?^3:?`?_7DW_HUZX[_
M`(*$?\FW:A_V$+3_`-#K\QH?\CM?]?/_`&X_2J__`")'_P!>_P#VT_+"OT?_
M`."92C_A4OBDXY_MLC_R!%7YP5^D'_!,K_DDGBC_`+#A_P#2>*OT+B?_`)%L
MO5?F?`<,_P#(QCZ/\C[#K#\<_P#(D^(/^P?<?^BVK<KF_B5,UO\`#KQ3*APZ
M:5=,I]Q"Q%?CM+6I%>:/UZKI3D_)GX@5],_\$\?^3C;7_L&77\EKYFKZ9_X)
MX_\`)QMK_P!@RZ_DM?NV<?\`(OK_`.%GX;E/^_T?\2/M+]N+1I=:_9C\7K!`
MT\UL+:Z"IU"I<1EV^@3>3[`U^2E?NCXD\/V7BSP]J>B:C'YVGZE;26EQ'G&Z
M.12K#/;@FOQ7^*'P[U/X4^/=9\*ZLF+O3IS&)-N%FC/*2+_LLI##ZU\KPABH
MNC4PSW3YOD[+\+?B?4\6X:2JT\2MFN7YJ[_&_P"!N_!'X%ZY\?-?OM%\.WVF
M6NHVEM]K,.I2R1^9$&"LRE8V'!9,@X/S#&<''LW_``[;^*G_`$$?#/\`X&S?
M_&:^=_AS\0-8^%OC32O%&A3+#J6GR^8F\9212"&C<=U925/(.#P0>:_5WX%_
MM3>"?CGI=J+'4(=)\1,H$^@WLRK<*^"3Y6<><O!.Y>V-P4\5WYYC,SP$E5PR
M3I]=+V?GY>9P9)@\MQT72Q#:J=-;77EY^1\4'_@F[\50?^/WPV?^WZ7_`.,T
MG_#M[XJ_\_OAO_P.E_\`C-?IU7@_[0'[7G@WX)Z5>6UO?6VO^+0K)!H]K('\
MN3IF=EXC`/52=Q[#N/F,/Q#FV*J*E1BI-^1]-B.'\IPM-U:TG%+S/CW_`(=O
M?%7_`)_?#?\`X'2__&:/^';WQ5_Y_?#?_@=+_P#&:\ON?VK_`(NW5Q+,?'VL
M(9'+E8Y@JC)S@`#`'L*]=_9/^)7Q=^,WQHT;2KCQQK4^BV3?VAJ@:X^4V\9!
MV'V=BB<<X<GM7U==YQAZ4JU2K3M%7>C/E:"RC$58T:=*=Y.VZ/T%^%OA>X\#
M_#/PGX>NWCDN]*TJULIWA)*-)'$J,5)`.,@XK\^?^"E__)=M"_[%N#_TJNJ_
M2ZOS1_X*7_\`)=M"_P"Q;@_]*KJOC.&9NIFG/+=J3/LN)(JGEG)'9.*/DJOH
M_P#:,_9E;P+\/_!OQ$\.V\C>']6TJQ;4X5RPL[MX$)D]1'(Q)YX5SC@,BCYP
MK]H_AOH.G^*/@+X3TC5;2.^TV]\.6<%Q;2C*R(UL@(/^<BOM\\S&IEDJ%:.J
MNTUW6GX]CXK),OIYE&O1EH[*S[/^MS\8K.\GT^[@NK6>2VN8'66*:%RCQNIR
MK*PY!!`((K]4/V._VH8OCKX7.D:Y+%%XVTJ(?:E&$%[%T%PB]CT#@<!B",!@
M!\$_M/?L^WW[/OQ"DTW,UUX>OMT^DWT@YDB!&8W(X\Q,@-C&<JV`&`'G7@OQ
MEJ_P]\4:=XAT&\>QU6PE$L,R?D58=U()!!X()%;YA@J&>X-3IO7>+_1_D_\`
M@&&`QM?(\6X5%IM)?K_E_P`$_<BBO+_V>OCSHWQ_\!PZUIY6VU.WVPZGII;+
MVLV/U1L$JW<9'!5@/4*_%JU&IAZDJ556DMS]EHUH8BG&K2=XO8*1J6D)Q6)L
M)^5&VDI?RH`2E^]244`%%%%`#=W3C%+N/H*XCXG?%[PA\&M#35O&&N6^DP2M
MY=M`<R7%W)VC@A0%Y7/'RH"?PKYD\6_&CXF?&S?;:0MW\)O!<G!F)1O$-\GU
M^9+)2/3?+[H:X,5C:.#ASUI6_-^B.O#X6MBI<M.-_P`OO/</B]^T_P"$?A'J
M']A#[5XJ\:RIOM_"^A*LUX0>CS$D);Q]/GE91CIN/%?.?BR3QU\>69OB1JBZ
M/X9<Y3P+X=N'6U9>PO;D;7NCZH-D7'W6ZU<\'^`]"\!V$EKH>GI:"9S+<3LQ
MDGN9#UDFE8EY'/\`>8DU#X^^)'AGX8Z*^K>*-8M](LAG:9FR\I`SMC099V]E
M!-?`8S/\1C)>QPB:3[:M_=L?9X3)Z&%7M<2TVN^R_P`S<TW2K/1=/@L-/M(+
M"QMT"0VUM&(XXU'0*H&`/I7*>+OBMI7AG5HM"LK>[\2^+)UW0>'M&C$UTP[/
M)R%AC]7D*K[FOD'XN?MR>)-8\5:;X<\->%]:TO2M0\IHUA80:QJ4<O$0@S'(
M(?,R-I".Y!4J1D5]#_L<_M(?#+7+5?#VE>#;WX>:G=WK6C3:@3<+J-Z%W&.2
M\(WO.1D[9<$\A<X('7E_#-2NU5QTK+MU?JSFQV>PHKDPJN^_1>B.^TKX#^)?
MB9MN_BEJ2V6CM\R^"]`N&6W(["\NAAYSZHFR/C^.O<]%T33O#>E6VF:38VVF
M:=;((X+2TB6**)1V55``'TJ]2;J_2<-A*&%IJ%**BO+]3X2OB:N*GSU9-L6H
M;RTM]0M9K6Z@CN;:9#'+#,@='4C!5E/!!'8U-174<IX-K?[.NH^!Y9=1^$VJ
M0Z+&6,DOA'5"TFD3D\GR2,O:,>>8\IZQUD>'?BQ:W>NQ^&O$VFW7@KQ>P.W1
M]6*XN<=6M9Q^[N%]T.X=U6OI"N?\;>`?#OQ(T*71O$VD6NLZ=(=WDW*9*,.C
MHWWD8=F4@CL:^9S+(<-CDY)<L^Z_5=3W\#G6(PEHM\T>S_1]#B]M&VN(U7X;
M?$#X0YF\,7,_Q'\)IR=%U.<+K%HGI!<-A;@#LDN'X`#GI5_P3\2M`^($=RNE
MW3+?V;;+W2[R)K>]LW_N30N`Z'ZC![$U^6YCD^*R]^_&\?YEM_P#]"P6:8?&
M+W96EV>__!.HVT;:7FFNZQ(SL0J*"2S'``KPMSV+B[:S/$7B72?".CW&J:WJ
M-MI6FP#,ES=R"-%]LGN>PZFO/[[XQW7BR\FTOX::5'XGNHW,4^N7#F/1[-AP
M<S`9G8?W(L^[+5OP[\&;?^UK?7_&6I2^-/$L)WPSWL82SLC_`-.ML,I'V^<[
MG..6KT(X>-/WL0[>77[NGS^XY76<]*:OY]/^"9W_``F'C/XK?N_!]D_A+PV_
M!\3:Q;'[5<+ZVEHV"`>TDV!SD(U=5X'^%>@^`I+B\LXIM0UJ['^F:UJ4IN+Z
MZ_WY6Y"^B+A1V`KL.:.:BIB6X\E-<L>RZ^KW?Y>14:*3YYOFE^7HA-M+S1S2
M;:XC<-M&VEHYH`3;1MI:-HH`\\^/'R_#U?\`L-:-_P"G.UK]!J_/GX\?\D]7
M_L-:-_Z<[6OT&K]2X6_W27^)_DC\_P`__P!X7H+MHVTM+7V9\N,I=M'\5.H`
M;MI*7\J2@!=M&VG4FT4`)MI**?0`W;1MI*=M%`#:7;3J;^5`!^-)2_=IU`"<
MTVBB@!]-_"DHH`?2?A2;:2@!?XJ2BEVT`'Y4E%+MH`2GTRB@!WX4#Z4G\5*/
MI0!^2W[='_)T_C;_`+<?_2&WKP:OU;^*_P"PYX$^,/C[5/%^LZMXBMM2U'RO
M-BL;F!(5\N)(EVAH&(^6,9R3R3]*Y+_AVA\,/^@[XM_\#+7_`.1J_6,%Q)@*
M&%I4IMWC%)Z=4DC\JQO#N/KXJK5@E:4FUKW=SZUHHHK\G/U4_(O]LSX;?\*T
M_:`\1011F/3]6?\`M>T_W9B2X&!P!*)5`]%%>(5^PGQX_9>\(_M#7&CW'B*X
MU2QN=,22.*;2I8HV=7*DJ^^-\@%<C&,;F]:\KB_X)I_"^.1&;6O%DBJ02C7E
MMAO8XMP<?0U^K8#B;"4\+3AB&^=*ST[?YGY9CN&L74Q-2>'2Y&[K7N=Y^Q3\
M-Q\./V??#XEC":AK0.L7)SG/G`&(>V(A%D=CFO=Z;'&L4:HBA$4855&`!Z"G
M5^98FO+%5IUY[R;9^E8:A'#4848;121^=G_!3K_DH7@W_L%R?^CC7Q?7Z^?'
M;]E/PE^T)K&F:EXBU'6K*?3[=K>)=+GAC4J6W$MOB<YSZ$5YC_P[0^&'_0=\
M6_\`@9:__(U?HV5<08'"8*G0JM\T5KIYGYYFF08W%XRI7I)<K\_)'J7['O\`
MR;3X#_Z\F_\`1KUQW_!0C_DV[4/^PA:?^AU[?\-_`.G_``N\#Z1X5TJ:YN-/
MTR(Q0R7C*TK`L6^8JJ@G+'H!69\8_A%H_P`;O!,WA?7;F^M-/EFCG:33Y$27
M<AR`"Z,,?A7Q5+%4XYFL4_AY^;Y7N?9U,+4EEKPJ^+DY?G:Q^*E?I!_P3*_Y
M))XH_P"PX?\`TGBJ]_P[0^&'_0=\6_\`@9:__(U>V?`OX"^'_P!GWP[?Z-X=
MO-2O;6]NOMDCZG+'(X?8J8!2-!C"CMZ\U];G>>8/'8.5"BWS-KH?*9+D>,P.
M,5:LERI/J>DUS'Q0_P"2:>+?^P1=_P#HEZZ>J&O:/#XBT/4=*N6D2WOK:2UD
M:(@.%=2I*D@C.#W!K\\IR49QD^C/T"I%RA**ZH_"NOIG_@GC_P`G&VO_`&#+
MK^2U]*_\.T/AA_T'?%O_`(&6O_R-7<_!K]C#P3\#O&L?B?0M4U^[OT@DMQ'J
M-Q`\6UP,G"0J<\>M?J.8<18#$X2K1IMWDFEH?F.7\/8[#XNG6J)6BTWJ>^5X
M#^UA^RY9?M!>'8KRP>*P\8Z;$RV5XXPL\>2?(E(YVY)*G^$L3T9L^_45^:8;
M$U<)5C6HNTD?I.)P]+%TI4:RO%GX9^*_"6L^!M?N]$U_3KC2M5M'V36MPNUE
M]".Q!'(89!!!!(K(K]J_BA\%?!?QDTU+/Q9H5OJ9C!$%US'<09_N2J0P&<';
MG!P,@U\G>,/^"8=I)-++X5\;S01<>7:ZQ9B5NG.9HRO?_IG7ZG@N*L)6BEB?
M<E]Z^5M?O^\_+L9POBZ,F\-[\?N?X_I]Q\*2>(-4FTU-/DU*[>P3[MJT[&)<
M=,+G'Z50K[&C_P""9/CDS8?Q5X>6+^\OGEOR\L?SKT7P1_P3)T"PN8Y_%?B^
M]U>-<,;33+9;12P(.&=BY92,C@*>>"*]&IQ!EE&-U4OZ)_Y'GT\@S.M*SIV]
M6O\`,^&OAW\-_$7Q4\36^@^&=,EU+4)CDA!\D29`,DC=$09&2?8=2!7ZQ?LU
M_L^Z9^SWX%_LN!TO=;O2L^J:BJX\Z0#`1>,^6F6"@_WF/!8UVGP_^&?A?X6:
M(-)\*:):Z+8YW.MNI+R-TW2.Q+.V.,L2<5T]?GN<Y]4S)>RIKEI]NK]?\C]`
MR?(J>6_O:CYJGX+T_P`PK\T?^"E__)=M"_[%N#_TJNJ_2ZO#OCE^R#X.^/\`
MXLM/$/B'4M<L[VVL4L$CTR>&.,QK)(X)#Q.=V96[XP!Q7'D>-I8#&*M6^&S.
MS.\'5QV#=&CO='Y&U^V7P9_Y(_X%_P"P%8_^DZ5\]_\`#M#X8?\`0=\6_P#@
M9:__`"-7U%X9T&W\*^&])T2T>22UTVTBLX7F(+LD:!%+$``G"C.`/I7K\0YM
MA<RITXX=NZ;W5CQ^'\IQ.75*DJZ5FEL[G*_&[X.Z-\<OA_?>&=8'E&3][:7J
MH&>TN`#LE4=^I!&1E2PR,YK\>_B#X#UCX8^,M4\,Z[;_`&?4]/F,4@&=CCJK
MH2!E64A@<<@BOW!KR#XZ_LM^"_V@I]-NO$(OK'4;!3''?Z5)'%,\1)/E.71P
MR@DL.,@DX(R<\V0YU_9LG2K:TW^#_P"#U.K/,E_M&*JT=*B_%?\``Z'Y=_`_
MXT:W\"O'EIXCT<^=&/W5[8NQ6.[@)&Z-CV/&0V#@@'!Y!_7SX:_$;1/BMX+T
MWQ/X?N#/IU]'N"N`)(7'#1R`$X=3D$9(XR"003\X_P##M#X8?]!WQ;_X&6O_
M`,C5ZQ\"OV:="_9\EU(>'-?\07ECJ`!FT_5+B"2`2#&)5"0H5?&5R#@@\@X7
M'5GN.RW,HJK1;51>6Z[/]/N.7(\%F.72=*LDZ;\]GW7ZGKM(:6D:OAS[83\!
M1^%)2[:`&KEJ3FA<Y]J^=OB1^V!I&CZI=^&?AUI__"QO%L#&*X^QS"/2]-?_
M`*>KS!4$?\\HP\G&"%ZUC4JPHQ<JDDDNK+A3G5DH05V^Q[QKVO:;X7T>[U76
M=0M=*TNTC,MQ>WLRPPPH.K,[$!1[DU\N>,/VMM?^(C2:=\'-+2+3&RC^.O$%
MNZVF.A-E:G:]R?1WV1\<%Q7GVI>#M:^)FK6^M_%37/\`A,-0@D$UKHT49@T7
M3F[>3:Y/F,/^>LQ=_3;TKLE````P!^E?#9AQ*E>GA%?S?Z(^NP>1/2>)?R7Z
MLY3P[\-[+2]<F\2:Q?7OBSQA<+MG\1:U()KHK_<B&`L$?/$<2JOL:Z/4]4L]
M%L)[[4+N"QLH$+RW-S((XXU'4LQ.`/K7#WWQ6DUS6KCP]\/M'D\;>(8&\NY>
MWE$6G:>W_3S=8*J1_P`\TWR''W>]=+X9_9M35[^VUSXGZHGC;5XG$L&E+$8M
M&L'ZCR[8D^:P_P">DQ8]P%Z5YF$R;&YM/VV(;C%]7N_1'H8K-,+EL?944FUT
M6R]6<KIOBSQ;\8&\GX;Z8EEH3'#^-->@=;0CN;2WX>Y/HQV1\?>;I4/Q<_97
MAM?@KXRET2&?QO\`$F[LT(U?7&$MQ<JDJ226T2C"0QNJNGEQA0=V#GK7T^JJ
MBA5`50,``8`I:_2<#E.%R^-J4?>ZMZL^$QF98C&2O4EIV6Q^>?B+XY?LS_'K
M4M-UCXF:5KGP^\?Z.J02-;P7<=Q;R1G(4/;*Q.UONEU5EQVJ./XE?#OQAHVE
M?!+]G;PA?ZB]]K5IJ=_K]S#*D=CY5Q'*UV\DO[TN!$!E@H`.%R2%K[H\3_"W
MP7XUN1<>(?".A:[<``";4M-AN'Q_O.I-:7AWPGH?A"S-IH.C:?HEJ3DP:=:I
M;H3_`+J`"O5Y6>=S(UJ***T,@HHHH`****`"O/\`XE?!'PO\4)8+Z_@FTSQ#
M:+BS\0:3+]FU"U]EE'WE]4<,A[K6G\0OBIX9^%^GPW/B'4EMI+EO+M+&%&FN
M[R3M'!"@+R-[*#UYQ7GWV+XE_&KYKZ2Z^%'@R3I9VTBMK]ZG_32092S4C'RI
MODZ_,AK.48S3C)73+BY1:DG8\B\4?&C7?@CXTM_`VOR6GQ'U6[98=/N?#[QP
M7@E<A8H[^!B$@+$\2!L'&=@K>C^%^O\`Q)D6Z^).I1OII.Y/"6C2LE@HZ@7,
MO#W)Z9!VQY'W3UK8^-/@/PK\-O#WPW\*^%M+M]-GO?&-E=+;0*7GNA#ODGGD
M<Y>0JH):1R3R,GD5Z#_%7Y-Q!3I9;74<-%1<E=VZ>G;Y:GZ7DM:IC:+=:3:B
M[>NG7N0:?8VNEV<-G96T-G:0((XH($"1QJ.@51P!["K'-'--KX>3YM6?5641
MW-'-'--H`=S1S2;:-M`"\T<TFVC;0`O-'-'-'-`'GGQX_P"2>K_V&M&_].=K
M7Z#5^?/QX_Y)ZO\`V&M&_P#3G:U^@U?J?"W^Z2_Q/\D?G^?_`.\1]!RT-2;:
M-M?9'RXZBF^M&V@!U-YHVT;:`%YH_"DVT;:`'4G-)MHVT`.IE+MHVT`'-+^%
M)MI*`'TW\*-M&V@!U-_"DI?PH`/PI*7\*/PH`5J,BFTOX4`)3Z;^%'X4`.IO
MX4?A1^%`!^%.IOX4?A0`OX4BT?A24`.6CGTI/PH_"@!<^U'/I2?PTOX4`&?:
MCGTI/PH_"@`R:-U'X4?A0`N?:DW4?A1^%`!DTN?:D_"C\*`#)IU-_"C\*`%S
M[4F31^%)0`N32Y]J3\*/PH`7/M1GVI/PH_"@`R:7/M2?A1^%`"Y]J,^U)^%'
MX4`+GVHS[4GX4?A0`N?:C/M2?A1^%`"Y]J3=1^%'X4`+GVHS[4GX4?A0`N?:
MC/M2?A1^%`!DT?A1^%<C\1_BEX3^$GAN77/&&NVNA:<K;%>Y?YYG/2.*,9>1
MSV1`6/84@.L[].*\F^,'[2'@[X-7$.G:A/<:SXIN4WV?A?18OM.HW`[-Y8($
M:?\`320J@P>:\-\8?'OXD?&C?:^$[:Z^%O@Z3Y6U>_B5M>O4[^3"<I:*1GYI
M-TG0A4-8G@WX?Z)X%AN1I5HWVNZ?S;W4;J5I[R]D[R3SN2\C'U8\=L5\KF'$
M%#"7A2]Z?X+U9]#@LEK8BTZONQ_%_(9XNUGXB?'K>OCC46\(^$9.G@SP[=,'
MG3TOKU</)D9S'%L3L2];&AZ'IWAO2[?3-(L+?3-/MUV0VMK$(XT'H%'`J_17
MYOC,QQ..GS597[+HOD?<X7!T,+'EIQMY]7\PYKYF^%_Q2T3]I3QA>Z'X]\2S
M^"+&.[:UMO!D$C6AU(@XVW%[D,S'G-NGEMCKN%?3->:?%G]GOP?\8(9)-4LO
ML>KF/RTU:S55G`[*^05E0?W9`P],'FN[)\9AL'6YL3#F71[V\['+F>'Q&(H\
MN'GROJN_E<^B?#?AG2?".BVND:)IEKI&EVR[(;.SB6*)![*,#_&M/)KX3TGQ
MY\9/V2PL.L1M\2/A[#P+C>YFM(QP/G;<\.!VD\R/_II$.*^IO@_^T%X)^.&G
M^=X:U56ODC$D^E7>(KN`'H2F3N7T="R'LQK]JPN+H8JFI4))H_*\1AJV'GRU
MHM,]&R:,FG45UG&,IP-+10`4RGT4`%%(<*,DX`[FO(-;^/C>(-6N?#_POT<>
M/-<@<PW.HK+Y6C:<_?S[O!#,/^>40=^,';UH;L.UST_7O$&F>%M(NM5UG4+7
M2M,M4+SWEY*L44:^K,Q`%>1?\+.\:?&(^1\,]-_L'PX_#>-_$5JP61?[UE9M
MAYO422[(_0/6AH'P#&KZO:^(OB7JY\>^(;=_-MK6:+RM)TY_^G:TR5W#_GK(
M7?C((Z5ZZM+5CT1Y]\//@CX>\`:A-K1:Z\0^++E=MUXEUN7[1?2C^ZK$`11^
MD<851Z5WTTJ00O)*ZQQHI9G<@!0.22?2I*\C_:TN9;7]F_Q^T,LD+OIK1%HV
M*MM=E5AD>JL0?8U,Y*G!R*A%U))'`^"=0?XM>.=4^)]TK'2W1M*\+0N,;-/5
MLR70!Z-<2*&!Z^6D0[FO1CQTJ&RLH--LX+2UA2WM;>-8HH8UPJ(HPJ@=@``,
M5/S7\_YAC)XW$SJSZ_@NB/V;!8>&%H1IPZ?B^K#FCFBCFO-.X*.:3FEH`.:*
M.:.:`#FCFCFCF@`HYKFO&/Q#T3P,+6/4;B274;UO+L=)L8FN;V]D[)#`@+N?
MH,#N16[X1_9\^(OQDV7GC2\G^&7A&3YET'2IU;6[Q/2XN5REJ#QE(MS\D%U/
M%>W@,IQ..=XQM'N]O^">5C,QP^$6KO+LMSS?XD:LGQ"OK7X>^%+>X\2^+'U3
M3;FYLM,C\U;"&*]AF>6ZD^Y`NR-L;R"3@`'-?HDO05RGP]^&/A?X3^'H="\(
MZ'9Z!I49W>1:1X,CGJ\C'+2.>[L2Q[FNK_AK]4R_`0R^C[&#O=W;\S\]QV,E
MCJOM)*UM%Z$E)M%'/I1GVKUCSA/XJ7\*6D_"@!:*3(I,^U`"_A0M&11^%`!^
M%'X4FZES[4`+2?A1GVI-U`"_A1Q2?PTN?:@`_"C\*;3Z`&4OX4+24`%%%%`!
M1110`444OYT`'\-)12_G0`E%+^=)0`4JT?G24`/IE%+MH`/X:2BB@!=M)2_G
M0M`"444OYT`)1110`O\`%2444`%%%%`!12_G24`*U)12_G0`E%+^=)0`44OW
M:2@`I=M)2_G0`E%%%`!2_P`-'YTE`"M244NWWH`2BBB@!/O51U35+31=-N+_
M`%"[AL;&V0R3W-S((XXD')9F8@``=S7A_P`5/VN/#_A+6+KPOX,L9OB'XV@.
MR?3=+E5;33V_Z?+L@I#_`+@W2>B5X/KGA?Q%\7-0BU3XL:TGB,1N);;PQIZM
M#H=DP.0?))W7+C_GI,6]E6O&QV:X;`KWY7EV6YZF#RZOC'>*M'N]CTKQI^V!
MJ/CB2;2_@QI,6JP9,<OC;6HW328NQ-M&,27C#G!7;'G'SGI7G&C?#B)?$?\`
MPE/B?5;WQMXS92IUW62&>`'JEM$`([9/]F-1[D]:ZZ.-(8U1%5(U&U548``Z
M`"G\U^;9AGF(QMX1?+#LOU?4^YP>58?"VE;FEW?Z(**.:.:^</;#FBCFCF@`
MHYHYHYH`0C*D$9![5X/\3/V3=#\1Z@-?\&W;^"/%4,AGAN+#<ENTO]XJA5HV
M/=XBI/\`$''%>\\T<UV87&U\'/GHR:?];KJ<M?#TL3'EJQNCY\\(_M;>//@A
MJEMX<^-F@SWUB[>5;>)M.0.T@[$[0J3_`$4)+_TR;K7UQX+\=>'_`(B:##K7
MAK5[76M,EX6XM9`P#=U8=58=U8`CN*\\UC1-/\1:7<:;JMC;ZEI]PNR:UNHA
M)'(OH5(P:^=]?_9I\2?#'7I?%?P5\17.AZAP9=&N9\Q3J/X`[Y#KZ),&`_A>
M/K7Z7EO%%.M:GBEROOT_X!\-C^'YT[SP[YEVZGW317RC\*_VYK%M4_X1?XM:
M4_@/Q-#A7O)49+*3/`9PQ)@!_O$O$>TIZ5]!>-?BIX4^'OA^'6M=UNUM+"YP
M+4JWFR7C-C:D$:9:5CD8"`DU]W"I&I%2B[H^0E3E!\LE9G65YW\0?CAH'@74
MX]"@CNO$WC"X3=;>&M$C$]XX[/(,A88_624JON>E<MYGQ,^-?$*W7PG\&2?\
MM9%1O$%\G^RIW)9J1W.^3V0UZ%\/_A?X9^%^FR67AS2X[+SV\RZNG8RW-W)W
MDFF<EY7/JQ-5=O8C;<\]'PK\8?&`BX^*&J+I6@/RG@?P]<LL#+Z7MV-KW!]4
M39'QSO%>O:)H>G>&]*MM,TFPMM,TZV01P6EI$L442CLJK@`?2K])MH2L3<6B
MBHKBXBM())YY$AAC4N\CMM55`R23V`%,1)NKR#]KO_DVWQY_UXC_`-&)7A%C
M\=OC!^UE\0-4T_X+W]KX'^'FBS>1<>++^R2YEO)!SB-)%(Y&&"``A2"S#<%K
M;^*GCOQ+-\$?BUX$\9WVGZSK^C:/:W]MKNEP^1#JEG-*4$C1!F$<BR0R*P4[
M?ND`9Q7-6DG3E\SIHQM4B>T\T<T<T<U_.T_CD?MD/A0<T<T<T<U!8GX4;J7F
MCF@`YI/PI&8(I9B%51DD\`5Y=J'QDN/%%]/I'PVTM/%=]$YBGUF5S%H]FPZ[
MYP#YS#_GG$&/J5K>CAYUK\JT6[V2]69SJ1I]=_O?HCT'Q!XBTSPMI-QJ6L7]
MMIFGVZ[I;JZE$<:CW)_EWKS7_A-O&/Q4_=^"K%O#'AY^#XHURV/G3+ZVEHV"
M<]I)MJ^BM6EX?^#$,NKV_B#QKJ<GC3Q%"?,@>[C"6-BW_3M:@E4(_OMN?C[U
M>E<UU<U'#_![\N[V7HNOJ_N.?EJ5?B]U=NOS?0E_8!^'FD:1I_Q)UBXB;6O$
M\/BNZTL^(M4VS:A););VS+&9<`A-SN=BX7GI7U]7S5^PW_R+?Q2_['N^_P#2
M6TKZ5Q7[/@W?#P;[+\C\LQ2M7FO-_F+^=)117:<P4OYTNT4V@`I?PI**`%_.
MDHIVT4`)^='YTZF4`%+^=)10`4OW:2B@!?SH_.DI?O4`)1110`NZC=1^-)0`
M4NZC\:/QH`,^]&?>C\:2@!<^]&?>C\:2@!=U&?>G4W\:`#=1NI**`%S[T`^]
M'XT?C0`;J/SIU-_&@`_&C/O1^-'XT`&?>C/O1QZTE`"Y]Z,^])2_C0`9]Z-U
M"T?C0`9]Z,^]!//6A:`#=1Q24OXT`&?>C/O244`+NHW4?C1^-`!NHW4E+Q0`
M;J-U'XT9]Z`#=1GWH_&C\:`#/O1NH_&C\:`#=1Z4?C1^-`#?PI#7->//B)X:
M^%_ANXUWQ9K=EH&CP</=7LH12W9%'5V/95!)Z`&OE_QA^T=X_P#C!OL_A_93
M?#SPK)PWBC6K8-JMVGK:6;\0`]I)\M@Y$8ZUQ8C%4<+#GK221TT,-5Q,N2E&
M[/=_C!^T+X*^"D=O!KE_)=Z]>`FP\.Z5$;K4KT_],X%YV^KMM0=V%?-OB[Q?
M\2OCR7C\1WLOPZ\%R<?\(QH-WG4+M/2\O4P5!'6*#`P<%VJOX/\`AWHO@J6[
MN[2*:\UB^.^_UK4IFN;^]?\`O33OEF]AD*.P%:/BCQ9HW@K1IM5U[4K;2M.A
M^]<74@1<]@/5CV`Y/85^?X[B&OB7['!II/KU?IV/L\'DM+#KVF*=VNG1?YC_
M``WX7TCP=H\&E:'IMMI6G0#$=M:QA$'J<#J3W)Y/>M.N1\#_`!4\-?$)[B#2
M+YA?VV#/IM[`]K>0J?NLT,@5PK#!#8P<]:ZZOCJ\*L)M5DU+K>]_Q/IJ<H2@
MO9M./2VWX!12;J,XXK`V%HHI-U`"T4GW:6@`HI-U'\5`"T44FZ@!:JZKJUEH
M>G7%_J5W!86-NADFN;F01QQJ.I9CP!7GNN?&:.\U2XT+P+IC>,]>A;RYVMY?
M+TZP;_IYN<%01_SS3<_'W1UJ+2_@S+X@U"WUCXC:HOB[5(G$MOIBQF+2;%NW
ME6Y)\QA_STE+-Z;>E=\<.H+FKOE7;[3^73U?XG-*MS/EI*_GT7SZG#^-+JW_
M`&J=);3/"FAV=YH44CQCQMJR,BV[CY7-BBE99''3<2B<8)<<4_\`X)O^"]'G
M\-^(]=N[""\UO3K^&QL[Z>,,]K"UG!*Z0CI$K22R,0@&2W.:[GQ'\%+?^T;K
M7?!6IR^!?$D^6EN+")7L[QO^GFU;Y)#_`+8VO_M=J\1^"_C_`,5_L1W5_H?C
M?P[+J_AG5KQ)VUFQ8$B01)"#$YVHX*Q+^ZD$3_W3+7Z+P_C:%W3A.R=K1>]^
MOD_E]Q\1G>%K64W&[UNUM;H?H=7F7QX_:&\(?L[^%DUGQ3=2F2X8QV6FVBA[
MF[<<D(I(&!D98D`9'.2`>D^'OQ.\,?%/1?[5\+ZO;ZK:J=DJIE9;=^Z2QL`\
M;_[+`&OCWP+8VO[07[9WQ)\<^*U%QX5^%[G3[&TE&Z))H6<!]O?#13R]/O&+
M^Z*^_;['Q:7<]M^%_P"U5<^+K[1H?%_PX\1?#JUUZ=;;1M1U4![:[E924B9L
M*T3N`=@9<-T!S@'WZORSU3]K/Q]^TA\5/"?A[2-4T]M`\0:_;>3X8@L6^U:2
MEM>12Q7$DY0$N40N2CLH4."%XK]2^:497%*-A:\,_;>UC4M#_95^(=UI7F?:
M6L4MW,7WA#)-'',?^_;OGVKW.J>JZ39:[IEWINHVL-]I]W$T%Q;7"!XY8V&&
M5E/!!!(Q5-75B5H[GY[_`!SU2\^!?[!_PITOPS#,=*\0M:W.NWEE(T1N$FB-
MQ+"95^9?-9MF[KM3;TXKB?V>?AI>Z;^RI\;O'LUA<:5HFN6Z6NA6=S*9&2U2
MX+N0Q`W+N=5W8&XQL<5]MV_[(?@F&T329-0\3W/A&)LQ>$I]<G;2D&<A/*SN
M9`>=C,5]JL?M5V-MI7[,'C6RLK>*TL[?34BAMX$"1QHKH%55'`````%<M:/N
M2;[?H=%*7OI+O^IJ<T<T<T<U_/$_CD?ML/A04<TFZN=\:_$+0/A[8Q76MZ@M
MLT[>7;6L:F6YNI.R0Q*"\C>R@^].-.522C!7;"4HP7-)V1T?-<'XR^,&D>%]
M4_L'3K>Y\4>*W7='H.C@23*#T>9B0D"<CYI"/;/2N?\`L_C[XL\W+7/PV\*O
MT@A96UJ\3_:<92U!'9=TGNE=YX-\!^'_`(?:7_9V@Z9#IUNS;Y60%I)W[O)(
MV6D8]V8DUV^SHX?^*^9]D]/F_P!%]YS\]2K_``U9=W^B.%7X8>(OB2PN?B3J
M2+IK'<GA'1966R`["ZFX>Y/3*_+'D?=;K7J.G:?::38P65A:PV5G`@CBM[=!
M''&HZ!5`P!["K/-'-<]3$3K63T2V2T2^7Z[FL*4:>O5]7N%'-)NI>:YEN:G7
M?L-_\BY\4O\`L?+[_P!);2OI1>E?-?[#?_(M_%/M_P`5W??^DMI7THO2OW?`
M_P"[4_\`"OR/R'%?[Q/U?YCMU&?>C\:2NXY1=U!-'XT9]Z`#=1NI*7\:`#=1
MNHS[TO!H`3=031^-'XT`&ZC=1Q24`+GWHW4?C2]:`$W4;J/QH_&@`W4;J2G?
MC0`VE6DI=U`"44OY4E`!1110`OXTE%%`!1110`4^F[J2@!?XJ2BB@`I?NTE%
M`"_PTE+NHW4`)12[J-U`"444OY4`&ZDI=U)0`4H-&>:-U`"444NZ@`6DI=U)
M0`44NZDH`7=1^-)2[J`#.*2BB@`I=U&ZC[U`#12T5X9\6?VL/#7P]U:?PSH-
MM/X]\=H,'P_HKJ1:D]#>7!_=VR_[YWG^%&K*4XTXN4W9+JRHQE.2C%7;/:+R
M\@T^UEN;F>."WA4R232,%1%`R6)/``'>OF?QQ^V-)XDN+C1O@UI4'BR=&,4W
MBS4"T>A6K#@^6R_/>,/[L6$]9!7F'B71?%OQKNA=_%;68K_30XD@\&Z.7BTB
M`@Y'G9P]XPXYEPF>D8KJ[:VALK>."WB2"")0D<4:A511P``.@'I7Q68<20IW
MIX17?=[?+N?68+(W.T\2[+LM_GV.1LOAX^J>(HO%'C;6KKQWXO3)BU+5%40V
M6>JVELO[NW7W4%S_`!,U=?--';Q/+*ZQ11J6=W.%4#DDD]!7#^(_BS:6>NOX
M:\-:==>-/&``SHVDX/V;/1KF8_N[=/=SD]E:M+1?V=]3\=2Q:C\6=5BUB(,)
M(O"&E,T>DPD<CSB</=L./OX3K\E>)A<JS#.)^VKMJ+ZO]$>KB,RPF60]G22;
M71?JSG[?XC:U\2KN33OA9I$>O(CF.?Q1J!:+1K9AP=KCYKIA_=BX]76O0?`?
M[.NDZ#J]OXC\57\WCOQC%\T>J:H@$%F?2TMA\D`_VAESW<UZI9V=OIUI#:VD
M$5K;0H(XH(4")&HX"JHX`'H*GK])R_)\-EZM&-Y=WO\`\`^&QV:8C&/WG:/9
M;?\`!.&^)7P9\+?%6*W?6;)X=5L\FQUK3Y#;W]DWK%.OS`>JG*GN#7DNJ1_$
M/X,Y_P"$@M9OB#X2CZ:_H]MC4[1/6ZM%XE`[R0\\9,8ZU])TC5T8[+,-CX<M
M6-WT?5?,PPN/Q&#ES4Y:=NC^1XMX7\6:-XWT:'5M!U.VU;3I?NW%K(&7/=3W
M5AW4X([BM?FJWCW]G72/$.L7'B3PM?S>!?&4OS2:KI:*8;P]A=VQ^2<>YPX[
M.*X&Y^(VM_#.[CT_XJ:1'H4;N(X/%&G%I=&N2>!O<_-:L?[LOR^CM7YAF7#6
M(PEZE'WX>6Z]5_D??8#/*.*M"K[LO/9^C/1^:.:9#-'=0I-#(LL4BADD0@JP
M/0@CJ*?7QOP[GTX<T<T44`'-'-8?C#QMH7@+1WU/Q!JEOI=DIVAYV^:1CT1%
M&6=CV502>PK@O[4\>?%CY=,AN/AUX6?KJ5]$K:M=I_TRA;*VP/\`>DW/T^1>
MM==/#2FN=Z1[O;Y=6_)&,ZL8OE6LNR_K0Z;QU\6="\"W4.G2&XU?Q!<KNM=!
MTF/S[V<>NP'Y$]7<JH]:Y?\`X07Q=\5/WOCN\/AS0'Y'A/0[DAY5]+R[7#/W
MS'%M7U9J[7P/\-M`^'EK/'HMCLN;AM]WJ%P[37=V_P#?FF?+N?J<#L!735M[
M:%'2@M?YGO\`);+\_,S]E*I_$>G9;?-]3/T/0=-\,Z7;Z9I%C;Z;I]NNV.VM
M8A'&@]E'%:'-%%<,YNH^:6YTI**L@YJMJ&GVNK64]G?6T-Y9SH4EM[A`Z2*>
MH93P1[&K/-%3&3B[Q%\7Q'SCXN_9;O\`PKK0\4_"+7)_"VMP#Y=/,Y6%E'/E
MQR$-M3_IE(LD7/"IUKQ[X>?%[QM\%_BWXVBUW3-#TJ7QF1/K-OXB@G@M!,`P
M:Y_<B4A',DA=D\R+YLEX_NC[N6L#QIX#\/\`Q"TG^S?$.EP:G:AM\?F`B2%^
MSQN,-&P[,I!]Z^RRWB2MAK4\1[T?Q7SZGS6.R.EB+SH^[+\'\NAR7[)?['W@
M[X-W4WCJVO-/\0Z[JB,UG=Z66?3[*W?JEJ7=V8$<&1F)(X&`3GZ@KX-_X53\
M3_V;=2GUGX4:U-KVA,YEN?#MX`[/W),6564_[<9CE]3*>*]L^"G[:'A#XG7$
M6C:Z/^$,\5^9]G:PU!R()INZ12L%P_\`TRD5)/\`9(YK].P.88;&0YJ,K^75
M>J/@<9@L1A9\M2/SZ?)GT-1117J'F!7C_P"UW_R;;X\_Z\1_Z,2O8*\?_:\_
MY-M\>?\`7@/_`$8E88C^&_0VH_Q%ZEWFJ.L:UI_AW3+C4M3O;?3M/MU+S75U
M*(XXU]68G`KS_6/C(=8U&XT7X>Z=_P`)CK,+>5<7B2^7IEBW_3>YP0S#_GG&
M&?U"]:-'^#/]K:E;ZW\0-1_X3+6H7\VWM9(O+TNR;_IA;9(+#_GI(6?T(Z5^
M"/#QA+FQ#Y?+[3^73U?XG[,JSFDJ2OY]/OZE)OB%XI^*/[GX>V(TC0WX;Q=K
MENP1U];2U.&E]G?:GIOKI/!?PET3P=J$FKN;G7/$MPNVXU[59//NY!W53@")
M/1(PJ^U=MCL.*7FLIXE\KA27+'\7ZO=^FB\C2-%7YJCYG^"]$'-'-'-%<)T!
MS1S1S1S0`<TFZEYHYH6X'7?L,_\`(N?%+_L?+[_TEM*^E:^:OV&_^1<^*7_8
M^7W_`*2VE?2M?NV!_P!VI_X5^A^0XK^//U?YA1117><H4OXTE%`!1110`OXT
ME+NI*`"E_&DI>*`$HHHH`****`"GTRE_*@`^]1^-'%)0`OXTE%%`!1110`4[
M:*;10`N.:-M"T?>H`-M)110`O\-.IE%`#Z*;_%24`+MI*5:2@`IV.<TG\-)0
M`OXTNT4VE_AH`.*,<TE+_%0`E+MI**`"G;13:5:`'4W;244`%%%+]Z@!U-VT
ME%`#Z;^-'\5)0`445@>,O&F@_#WP]=:YXEUBST+1[0;IKV^F6*)/09/<]`!R
M3P*`-[=[\UYS\6OCQX+^"FGP2^)M6\J_N\K8:/9HUQJ%^_\`=@MTR[\\9QM'
M<@5X/XN_:B\:_%;?9?"W3V\)^'7X;QIXAM#]HG7^]96+X.#QB6?`YXC;K7(>
M$_AOI/A6^N]6+W6M>)+[_C]\0:Q,;F_NO9I6Z+Z(NU!V45\OF&>X?!WA#WY]
MELO5GOX+)ZV*M*?NQ\]WZ&CXO^(OQ-^.F^&\N+CX6>"I.!I.EW`;6[U/^GBZ
M3Y;92.L<&6Y(,G:E\*^#]$\#:/'I>@:9;Z78H2WE6Z8WL>K,>K,>[,23W-3^
M(/$6E^%=)N-4UG4+;3=/MUW2W5W*(XT'N3_+O7&:7?>//C-M'@RQ;P=X6?KX
MLUZU/VB=/6SLVP2#VDFVKSD*U?&WS+/:EE\/W)'U'^Q91"[T?WMF[XW^)6@?
M#^&V&JW3-?W;;++3+.-I[V\?^Y#"@+N?H,#N16?I?PX^(/Q>VS>)KF?X;^$W
MY&C:;.K:Q=I_TWN%RML#W2+<_)!=:]*^&OP1\,?"^2>^L()]3\0W:XO/$&KR
M_:=0N?9I3]U?1$"H.RUZ!NK[G+.&\/A+5*OOS\]EZ(^1Q^>5<5>%+W8_B_F<
M]X)\!>'/AKH":1X:TFUT338R7,=NN-[=W=CR['NS$D]S7#ZW^UE\'?#NK?V9
M?_$708[Q6V.D=V)51NX9DRJGZD5R7[6_B[2M)N_AMX>\5ZI+HO@+Q%K3VVNW
M:2-$DD:0,\5O+*""D4DFT.<CY5()"[C7S9XB_P"":&M7GC3Q#JGA#6_".H^%
M-<2?[(-4CF#Z>LKA@T*PJ49HQE4;<!@]*^MNX:11\VDI:R9^A'A[Q+I/BW28
M-4T/4[/6--FYBO+"=9HG^C*2#6E7QQ\)_#_A?]G?XY?#/X9^"_$/]KZM?:9>
M0>+;:V;,,GE0F6&[EC4E8IMX,8_B*,`Q.%)^QZM.Y#5A/NT;J6BF2%07EG;Z
MA:36MW!%=6LR&.2&9`Z.IX(8'@@^AJ>B@#P/6OV=]2\#S2ZC\)=5AT:(L9)?
M".JEI-(F)Y/DD9>T8\_<RF>J=ZS/#GQ8M+S74\->)M-NO!?B\CY='U8@"YQU
M:VF'[NX7W0Y]5%?1VZO#?C-X\\'^.UO/`-GX47XK^(5(\W2+3:+?3G[27-X?
MEM6'.,'S?[JFOF,RR+"XY.=N6?==?5=3Z#`YQB,+:%^:/9_H^AM7=W!I]K+<
MW4\=M;1*7DFF<*B*.223P`/6O+IOBQK7Q"F>R^&>F1W]IDI+XKU56338O7R%
M&'NF'/W,)G&7KQ;3?AY\0[7QMK^E^,%3XHZ#X0N;>)O"XOY`(O-@CN5:,RX%
MZ8Q)L`N#D[<@@G%?2O@#XC>&O'EG(FA7(CGLL17.E3Q&WNK(C^"6!@&3'0<8
M/8D5^:8C`QRZ4M.>4=^R]5O?ULO4_0,/B_KD8R3Y$]N[]'L97@_X.:;H.L)X
M@UR]N?%WBS&/[:U8`F#/5;>(?)`OL@SZLU>@4<T<UX52M.L[S=_ZZ=OD>K"G
M&FK15@HHYHYK$L.:*.:.:`"DVTO-(U`"\T<T<T<T`'-><?%;X!^$?BY!(^K6
M7V75?+\M-6LPJW`7LKY!65/]B0,OL#S7H_-'-;T<14P\U4I2<6NJ,:E&%:+A
M45T^Y\Q:5XT^,O[).V+4%/Q&^'<'`D+.9+6,=,,=TD&!V?S(O]J(5]7_``4^
M.?A7X^>%)->\*W4LL,$QM;JWN(]DEM,`&,;8)5N&!W(S*<\&LS@C!'%>=3_"
MF?PKK%UX@^&VK?\`"%:W</YMW9I%YNE:BW_3Q:Y`#'IYD91^>IZ5^AY9Q2M*
M>,7_`&\OU1\7C^'[WJ89_)_HSZ9KQW]KZ-9OV:_'T;@,C6&U@>X\Q,U!X3_:
M1M[74[70/B/IW_""^()F$5O=2R^9I.H/V\BZP`&/_/.4(_.`&ZU9_:Z.?V;?
M'AZ_Z`/_`$8E??>VIUJ#J4I*2:W1\:J,Z-90J1LT]F&DZ+8>']-M].TNRM].
ML+=`D-K:Q"..-?15`P*N;:7FD_"OY[JR<JDFS]III*"2#=2\T<T<UF6'-)NI
M>:.:`#FDVTO-)ZT`'W:7FCFCFA;@==^PW_R+GQ2_['R^_P#26TKZ47I7S7^P
MU_R+GQ3_`.Q\OO\`TEM*^E%Z5^[X'_=J?^%?DC\AQ7^\3]7^8_\`AI,9H_*D
MKN.4*?3*7\J`#;2444`%+MH_*DH`7;1^5)2_E0`=>])110`OY4;:/RI*`%VT
MOXTVE_*@`VT;:2B@!=M&VC'-)0`OY4;:-M'Y4`)2[:-M&V@`VTE+MHVT`&VC
M\*/RH_*@`VT;:7:*3;0`?E1MHVT;:`#;1^5.II%`!CBC;1MHVT`'X4;:/RHV
MT`&VC;1MHVT`)12[:-M`!MH`HVT;:`$I=M&VC\J`#;24NVC;0`?A24NVC;0`
MW@5%-,D,;R.RHB@LS,<``=237CGQ=_:B\)_"G4V\/6D=SXP\;LFZ+POH.V6X
M0'H]PY(2VCZ?-*1Q]T-TKYW\66_C?XZR&7XGZM':Z`QW1^!_#\SIIX'4"[FX
MDNVZ94[8LC[AZUY.,S/#X&-ZLM>RW/1PN`KXM^Y'3N]CU7QW^V-;7UY<Z%\(
M]+A\>ZS$YBN-=DE,6@V#C@[K@9-PXX_=P;O0NE>2?\(#>>*O$,'BCXAZY/XZ
M\20-OMFO(Q'I^G'TM+0$I%V&\[I#CEZZS3]/M=*LH;.QMH;.T@01Q6\$82.-
M1T"J.`/858K\WS#/L1C+P@^2'9;OU9]U@LHH86TI>]+N_P!$([+&A9B%51DD
MG``KSG_A9VH^/-2GT?X7Z.OBR[B<Q7&NW#F+1;%AU#S@$S,/^><(8^I7K6;^
MTO\`#/Q'\4_A_#IGAK45M+NWO4NYK264QQ7\:JX^SN<,I4L5.UU*G;@XZC*^
M#_[9EGX.FM?`WQ3\-+X`U"RC$45U:6GDV(C'`9HE)\E/]M#)%ZNO2O0R'+,'
MC7[2O4NU]G;YOK]QQ9OC\3A5R4(63^UO\D>N^"_V<=/M=6M?$?CK47\?>*H#
MYD$M[$$L+!O^G6UR40CC]XVZ3C[W:O9*K:=J-KJ]C!>V-S#>V<Z"2*XMY!)'
M(IY#*PX(/J*L?=K]9I4J=&"C3BDET1^<5*DZLG.H[M]Q:***U,#F?B-\-_#?
MQ8\)W?AOQ7I4.KZ/=8+P2Y!5A]UT889&'9E(/6OEFZ_X)B>#8;B5-&\<>*M)
MTN1LM8+)`ZX],^6,_P#`@3ZYK[,HI.*>Y2DUL>0?`?\`97^'_P"SK%=2>%M.
MEDU6[3R[G5]0D$MU*F<[`0`J+D`[450<#.<"O7Z**:26PF[[A116+XO\::%X
M`T*XUGQ'JUIHVEP??NKR4(N>RC/5CV49)["@1M5Q'Q&^,7AGX8_9;?5+F:[U
MJ]XL-"TR$W.H7K>D4"_,1ZL<*.["N)_X2[XA_&C]WX/LIOAYX1DZ^)M;M<ZE
M=IZVEF_^J![23\\Y$9ZUVWPY^#OAGX8_:;C2[:6[UJ]P;[7=3E-SJ%ZWK+.W
MS$>BC"CL!2O?8JUMSB#X1^(?QI_>>,+R;X>>$I.GAG0[K.I7:>EW>)_JP>\<
M'.#@R'I7J?@_P7H7@#0K?1?#FDVFBZ7!]RULX@BY[L<?>8]V.2>I)K;HHL)L
M^$/B9\6?%/P?_:,^*FKQ>''UKP2UYIR:A<HFS[-+_9]O@^=DJF01Q*JH?^>B
MG@]S93?#K]H^&+5M)OIK#Q-8(-E]9N;+6-/SR`W<H<]&#1MVR*]6^%<23?&7
MXXQR(LD;ZIIJLC#(8'2[?((KSWXM?L.Z+K5\/$'PXOCX%\20,98H;=G2S+DY
M.S9\UN2>IC^0_P`4;U\MC\EABINO1ER5._1^J/H\#F\\-%4JL>:';JO1E3_A
M-/&/PK_=^-K)O%'AY.GBC0[8^="OK=VBY(`[R0[E]56O2=`\0Z7XITJ'4M'O
M[?4K"==T5U:RB2-A[$?R[5\[Z3^T%XT^#NN0>%_C)X>NXG<[+?6K6$,9@/XL
M(-EP,=6APX_BA6N[C\`:%XK7_A,_A=XDAT#4+P^8]YI6V?3K]NXN;;(5F[%A
MMD'][M7YUC<OE0GRXB'(^DEK%_=M\ON/N<)C85H\U&7,NSW7^9Z]17ENG_&6
MX\+WT&D?$G3$\*W\KB*#689#+H]ZW;9.0#"Q_P"><H4^A:O45=7565@RL,@@
M\$5X-3#SHVYEH]GNGZ,]>%2-3X?NZKU0M%)^-+7.:!2$4M(10`O-'-'-'-`"
M?>I>:1J-M`"T<T<TFV@"GK&C6'B'3;C3M4LK?4=/N%V36MU$)(Y%]&4@@UXO
M\2?@_P"--.^&NO>%_A]KWVSP[J-OY)\+Z_*TJ6XW!O\`0[@G?%]T`1N63GC9
M7NO-'->CA,PQ."?[J=EU71^J.+$8.CB5:I&_9]5\SB/!7Q<T3QCJ$NCR"XT+
MQ-`NZXT'5H_)NHQW91DB5/\`;C++[UV_-<YXV^'N@?$*QCM=;T]+EH&\RVNH
MV,5S:R=GAE4AXV]U(]ZX?[1X^^$W%RES\2?"J?\`+>%576K-/]I!A+H#U7;)
M[/1[.GB7>D[/LW^3_1V^97-.C_$5UW7ZK_(];YHYKG_!OCO0?B#I9U#0-3AU
M"W5MDJIE9(''5)(VPT;#NK`&N@YKBG3E3;C-6:.J,E)<T7=!S11S1S68PHYH
MYI-M`"\T<T<T<T+<#K_V&O\`D6_BG_V/=]_Z2VE?28KYL_8:_P"1;^*?_8^7
MW_I+:5])BOW;!?[K3]%^2/R'%?[Q/U8[;1MH_*C;7><H;:7I2;:7:*`&T4NV
MEVB@!M+MI=HI-M`"44NVEVB@!-M'W:-M&V@!*7;3J;MH`2BEVTNT4`)MI*7;
M1MH`/PI*7;24`+NH_"C'%&V@!**7;1MH`/XJ2EVTNT4`+3?PI=HI-M`!^%*U
M)MI=HH`3^*A:-M&V@!U,I=M&V@`W4ZF[:7:*`$Z=J,^U&VC;0`E+^%+M%)MH
M`-U)2[:7:*`$_"A:7:*3;0`E%+MHV^]`"4FX^U97B3Q1I'@[1KK6->U.TT;2
M;5#)<7U].L,,2^K.Q`%?+?C#]J[Q/\2]]C\(=,&F:*_RMXZ\16K")Q_>L;-L
M/-[22[$]`XKEQ&)I8:'/5DHKS.BC0JXB7)3C=GO_`,5/C3X/^"NDQ:AXNUF+
M35N&,=G9H&FN[V3_`)YP0("\K=.%!QGG`YKYD\6_%[XF_''S+>T-U\)?!<AQ
MY<$BMXAO4_VY!E+-3Z)OD_VTZ5B^&?AKI^A:S<:_?W5YXE\772[;KQ%K<OVB
M]D']Q6(Q%'Z1QA5'I76U^?YAQ)*=Z>%5EW>_R/L\%D<*=IXAW?;I\S!\'^!]
M#\!Z:UAH.FPZ?`[F25ERTD\AZR2R,2TCGNS$D^M;W-%%?$2J5*LG*;NWW/JX
MQC32C%62#FCFBBLR@YKG/''P]\._$;2/[.\1:7#J5NIW1.^5E@?^_'(I#(WN
MI!KH]OO16E.K.C)2@[-=49RIQJ)QDKIGR_'\-/BI^S+?3:I\+-8E\2>&"YEN
M/#EZ@D;'4GR@55S_`+<)CD]5E->Y?!/]LSP;\5YH=(U0GPAXJ9_(.FZB^(II
MNZ0RD+EO^F;A)!_<[UUU>:?%C]GOPC\7(99=1L_L.L,FQ=6LU59B!T60$%94
M']V0,!VP>:^\RWBB=.U/%JZ[K?YH^1Q_#\*MYX=V?;I\CZ>I/PKX3TGXA?&/
M]DUE@UM&^(?P]A.U;AI',EK'T&)&W20X&/EE,D7_`$UC'%?4_P`(?C_X+^-E
M@9?#>J*;^.,23Z5=@17D`/1C'GYE/:1"R'LQK]*PV+H8N"J4I*2/A<1A:N&E
MRU(V9Z-12;:6NLXPJ.>>.UADFFD2**-2[R.0JJH&223T`KS7QO\`'?2O#^N2
M>&/#MA=>./&P`_XD6C%6-MGHUU,?W=LGO(=Q[*U8<'P5U[XG3QW_`,7=7BU.
MS#"2+P7H[/'I$/.1Y['#WC#C[^(\](Z5^Q5NXZ\^.FI?$"[FTKX1:1%XG>-S
M%/XJOV:+0[1@<';(/FNG']R'CU=:U?"'P%L;'7(/$_C+5+CQ_P",HOFBU+5$
M"V]B?2SM1^[@'^T,N>[FO3+*RM].M(;6TMXK6UA01Q00H$1%`P%51P`/05/1
M;N%^P5P'Q@^.?@KX$:"FK>,]9CTR&8E+:W53)<7+`9(CC4$MCC)Z#(R1FN^)
MP,GC%?GM\)?[$_:"^)_Q(_:(^(Y%[X$\'22P:)97"^9"J0@NIV'ABJ;'V_Q2
M3Y_A%*3MHAQ5]SZV^#W[2G@?XX226WAZ[N[;4EA^TC3=6M'M;AX,@><BMPZ9
M(&Y2<9&<9%>J5^>O@G]JWQ)\?OVGOA;IDGA;2-,@CNY=5TR\TV_6[N(]/DM+
MA)H;ED9E5F`0LA",K1J".0:_0JB+N$E8\A^$_P#R6KXW?]A;3?\`TUVU>O5Y
M%\)_^2U?&[_L+:;_`.FNVKUVFA,Q_%?A'1/'.AW&C>(=*M-9TNX&);2\B$B-
MZ'!'!'8CD=17R7XX_8]\6?"W6+GQ1\%=?NE9COGT&^F#/*!_"'D.R<8Z+-AQ
M_#,O2OLRD6LZM&G7@X5(II]S6G6G1DITW9H^(_!_[3VB^()+OPE\4M%3PMJZ
MXM[R+48"+*0MP%E609AW=A(-A_AD>NO7X:Z[\.E%Y\,M3CFTH_O&\)ZQ,SV+
M+U_T6?E[8GLOS1\_=7K7N7Q5^"'@_P",VFI;>)M)2>YA5EMM2MSY5Y:YZ^7*
M.0#W4Y5NX(KY1UCX0_%[]E622\\'7+>//`D9+OIIB9I+=.^8$!:/_?MP5[F`
M=:^&QG#TJ=YX-Z/>+U3].Q]?@\[4[0Q2U6TENO\`,]<\%_&#2O%6J'0]0M[G
MPSXK1=TFAZL!'.P'5X6!*3I_M1D^^.E=WS7AW@_XF_#C]J72VT._L$;6+:/[
M4VEW9'VBWPP7S[>>,]F.-\;!@>&"GBM?R?'WPGYMVN?B1X43_EC*RKK5FG^R
MQPET`.S;9/=S7P-?!I3=.W)-?9E^C_*_WGV-+$<T%-/FB^J_5'K7-'-<YX*^
M(6@?$+3Y+C1-02Y,+>7<VKJ8[BUD[I-$P#QM[,!71$<UY4Z<Z<G&:LT=\91F
MN:+NA>:.:**S*#FCFD_&EH`.:.:*.:`#FCFCFB@`YHYHYI/XJ`.$\:?"#2/$
MVJ?V[IUS<^%_%:+MCU[26$<S`=%F4@I.G3Y9`?8CK6"GQ0\0_#9Q:_$K3D.F
M`[4\7:+$S61'8W,/+VQZ9;YH\G[PZ5ZU3719$*L`RL,$-R"/2NZ.)NE"LN:/
MXKT?Z.Z.:5&SYJ;Y7^#]40:?J%IJUC!>V-S#>V<Z!XKBWD#QR*>A5@<$>XJS
MS7EFH?!NY\+WT^J_#;5$\+7LKF6?19D,NCWC'KN@!!A8_P#/2$J?4-5GP_\`
M&:%=6M]`\::;)X+\1S-L@BO)`]E?-_TZW(`1R?[C;7&?NTY8;G7-0?,NW5?+
MKZJ_R!5N5\M56??H_F>E<TG%#4O-<!TAS1S11S0@.O\`V&O^1=^*7_8^7W_I
M+:5])KTKYK_8;_Y%OXI_]CW??^DMI7THO2OW;!?[K3]%^2/R'%?[Q/U?YC_P
MI-U&VC;7><H?A1^%&VC\*`%R*/PI-M&V@`_"C\*/PHVT`'X4?A1MHVT`.IE+
MMHVT`'X4?A1MHVT`'X4?A1MHVT`'X49]J7:*3\*`$I?PI**`%_"CFC=24`%%
M%%`"[:7:*;10`44OYTE`!2[:2B@!?XJ2BB@!=M)110`NVDHI?XJ`#;1^%'YT
M;J`'4RBE_BH`2BBB@`I*4]J\A^,'[3'A#X/WL>CW$ESXC\8W";K7PMH2"XOW
M!Z.ZY"PQ_P#324JO7!/2LY3C!.4G9(<8N3M%79Z[N"C)X`ZDU\X?$7]L33+?
M4KOPW\,=-'Q%\3V[&&XNX9O*T;37[_:+L`AF'_/*$._!!V]:\C\77WC[X][Q
M\0=1'AWPI)]WP3X>N66.5?2^NQM><^L:;(_4/UK=TC1K#P_IMOIVF65OIUA;
MJ$AM;6,1QQKZ!0,"OC<QXCI4;T\*N:7?I_P3ZK!9'4J6G7?*NW4Y:\\#ZI\0
M-<M_$'Q0UUO&^L0/YMIIYB\G2--;_IWM,D%AT\V4NYQU'2NT6EYHYK\\Q.,K
M8N?/7DV_ZV['VE##TL-#EIQL@HHYHYKC.D**.:.:`"BCFCF@`HHYI/YT`+11
MS1S0`A`8$$9!&"#7@_Q*_9/T?7+Y=>\$WC>"O$L$AGADLRR6S2GDL%0JT+'N
M\17/\0?I7M&O>(-,\+:7-J>KW]OINGPKNENKJ41QH/<FO-/^$W\8?%;]UX'L
M3X:\/OP?%6MVQ\V9?6TM&P6SVDEVKZ*U>M@:F)P\O:4I\B6[Z>GGZ6N>?BJ=
M"M'DJ1YK].O_``#D/#/[9'C'X&ZM'X8^-6C37RB)Y+?6K`(;B6)!EGP-L=PH
M&,LOER#O$>6KW#^Q/B3\:OGURXN/A=X-DZ:1ILZMK=ZG_3>X7*VH/&4BW/R0
M9%Z5\R?M0?L]G3_ABE_X:T?4_%GB1;MY=2U:=_M>I3Q-:7$6<G!V!Y$_=Q``
M#D+Q7W1X'^('AWXD:%'K'AG6+76=.<E3+;/DQL.J.I^9&'=6`([BOV/*<>L?
M1YTTVM'T^=KWUZ'YEF6">#J<J6CU77Y7VT#P1X!\._#?0X](\,Z1;:/IZDN8
MK=,&1SU=V/S.Y[LQ)/<UT&ZEHKW#Q`I-U+2;J`$8!@0>AKXNT#X`^,OA+\*/
M'GP>7P3=>._!OB"ZN+C3-8T;5K6TFMXY0H$<ZW#*5=#&IW*'!ST[5]IT4FKE
M)V/E7]BW]BVW_9QAO?$6NW,.I>--1B,!\@[X;"`D,8D8@;V)"[GP!P`!C);Z
MJI-U+0DDK(&VW=GD/PE_Y+5\;O\`L+:;_P"FNVKUZO(?A/\`\EJ^-W_86TW_
M`--=M7KU"!B;J6BBF2%)D4;J6@#XCTVQMK/_`(*`>/#;P10%],E9_*0+N)M]
M)8DXZY+,?J2>]?1-?/EMS_P4`\<?]@J3_P!)M(KZ#YK\:XH_W_\`[=7ZGZGP
M_P#[DO5_H<1XU^$NB>,=2CUB-KC0_$T"[;?7=)?R;I1V5C@K*G^Q(&7VKF_^
M%C>*?A:OD?$/3QJNB+POB[0[=C&B^MW:C+P^[IO3GG;7K?-(1D$'I[U\Y#$O
ME4*RYH_BO1[KTU7D>Y*BK\U-\K_!^J*>CZQ8>(--M]1TN]M]1L+A0\-S:R"2
M.1?4,#@U=YKS'5_@R='U&XUKX>ZG_P`(=K$S>;<6:Q>9I=\W_3>VR`K'_GI&
M5?GDMTI-%^,W]DZE;Z)X_P!,/@W69F\JWNI)?,TN^;_IA<X`#'_GG(%?GH>M
M7+#*:YL.^;R^TOEU]5^`*LX.U56\^GW]#T_FCFCFCFO/.D.:.:.:.:`#FCFD
MVTO-`!S1S1S1S0`<T<T<T<T`)MK.\0>'=+\6:3/I>LZ?;ZGIUPNV6VNHA(C?
M@>_OU%:7-'-7"3IN\7J)I25F>2_\(9XR^%7[WP9?-XJ\.)U\+ZW<G[1`OI:7
M;9.!QB.;([!UKJ?`OQ7T#QY-/8VTD^FZ[:C-WH>J1&WOK;W:,_>7T=2RGL37
M8\UROCGX9^'_`(APP?VO9L+VU.^SU.TD:"\LW_O13)AD/MG![@UV_6(5M*ZU
M_F6_S6S_``?J<WLYT_X3T[/;Y/H=5S1S7D?]M>._A/\`+KEO/\0?"R<#5M.@
M`U:U3_IO;KA9P.[Q8;@DH>M>@^$_&.A^.M&CU7P_JEOJ=@YV^;;OG:PZJPZJ
MP[JP!'<5G4PTH>^M8]UM_P`!^3*C5C)\KT?9_P!:GI?[#/\`R+?Q3_['R^_]
M);2OI(5\V?L-?\BW\4_^Q\OO_26TKZ3%?M6!_P!UI^B_)'Y3BO\`>)^K';:-
MM)17><H44OYT?G0`;:=3**`"EVT?G1_#0`;:7\*;10`4NVDHH`7\*2E_.DH`
M7;1MI**`%VT;:2B@`HHHH`7;1MI**`"BBB@`HHHH`**?3*`%VTE%%`!12_Q4
ME`!2[:%I*`"BBE6@`VTE%%`!2[:2L_6-:T_P[I=UJ6JWUOING6L9EGN[R58H
MH4'5G=B`H'J30!>;M7&_$SXN>$_@[X?_`+8\8:Y;:+9,WEPB4EIKB3M'#$H+
MRN>RHI/M7@'B_P#:\UGX@>;IOP;TJ.YL22DGCK7H733D'0FT@^62[/7#'9%D
M?>8<5Y_H7PYMK3Q`_B;7]1O?&/C*52LGB#6W$LZ`]4@0`);Q]?DB51ZYZU\Y
MF&=X;!7@GS2[+IZOH>Y@\HQ&*M)KECW?Z(Z3QA\</B5\;-UKX=CO/A/X.DX-
M]<*C>(+U/]A/F2R4CN=\OLAK)\&_#_0O`-K/#HUB()+E_-N[R5VFN;N0]9)I
MG)>1CD\L371`T5^;8_-L3CG[\K1[+;_@GW.$R^A@U[JU[O?_`(`FVEHYHKQC
MTPHYHHYH`3;2D4`T4`)MHVTM%`!1110`FVEHKAO&?Q>TGPMJ@T2Q@N/$OBJ1
M=T6A:2HEG`/1Y6)"0)_MR%1Z9Z5M3HSK/E@KO^ON^9$YQIJ\G8[=F"*68A5`
MR2>@%>7ZE\99O$U]/I'PWTU?%FH1.8KC5I)#%I%DW?S+@`^:P_YYQ!CZE:KK
M\,_$7Q+87/Q(U)(=)8[D\(Z+,RVF.PNI^'N#ZJ-L?'W6KU'3=,M-&L(+&PM8
M;&RMT$<5O;1B..-1T"J.`/85UVHX??WY?^2KY[OY:&%ZE7;W5^/_``#SW0?@
MS%<:M#K_`(WU-_&GB"%O,@-U&$L+!O\`IVM<E5(_OMN?C[U>ET45RU*\ZSO-
M_P"2]%LC:%.--6BOZ\V%?./Q6W^#?VJ/A1J'A^630[K6KE8=5>P/DC48_MMG
M%MN`.)0$FD`W9(R".@KZ.KYP^/7/[2WP0_Z_8_\`TY:?7T7#4FLQBD^_Y'AY
MY%/!2OY?F?;MQ<16EO)//(D,,:EWDD8*J*!DDD]`!WKQ#3?VWO@IJWC(>&[7
MQS:/>M)Y"W+0RK9L^<;1<%?+Y/1MVT]B:\K_`&Z?%&O>/O&G@'X!>%[MK&Y\
M7O\`:M7N$SN6R5F`!QU3]W,[#C/D@=":Y'XQ?&KP'^R_X?U7X2^"OAW8^)?#
M^EVL-OXLGN+R.%R+@;0#D%YI6#9+X*H64<=%_:'*Q^5J-S[U_6EKS/\`9FO-
M2U#]GOX=7.KM(U_+H5HSM,<NX\I=C-ZDKM)]S7IE:+4AZ!1110(***3[U`'D
M?PG_`.2U?&[_`+"VF_\`IKMJ]=KR'X3_`/):OC=_V%M-_P#37;5Z]26Q3"BB
MD:F2+112?A0!\4V__*0#QQ_V"Y/_`$FTBOH2OGNW_P"3_O'/_8*D_P#2;1Z^
MA*_&N*/]_P#^W5^I^J9#_N:]7^@<TFVEI&KXX^D%YJEK&BZ?X@TV?3M3LK?4
M-/N%V36MU$)(I%]&4@@U<6EYJXR<'S1!I-69Y)_PKWQ5\+?WWP_OO[9T1.6\
M(ZY<,4C7TM+HY:+V23<GIMKI?!/Q:T3QG?RZ0RW&A^);==UQH.K1^1>1C^\J
MYQ*G^W&67WKM=M<YXV^'>@?$*QBMM;L%N7@;S+:[C8Q7-J_9X95(>-O=2/?-
M=WMZ=;2NM?YEO\UL_P`_,Y?92I_PGIV>WR['1[:7FO)?M7C[X3<7:7/Q(\*I
M_P`O,"*NM6:?[:#"70'JNV3_`&6-=WX.\=Z!\0-+_M'P]J<.I6RMLD"$K)"X
MZI)&V&C8=U8`^U95,-*"YX^]'NOUZI^II"M&3Y7I+L_T[F_S2;:/XJ/NUR&P
M-2\TFVEYH`3;2\T<T<T`'-'-)MI>:`$:EYHYHYH`.:\^\7?!K3]8U:37_#U]
M<>#O%;#YM6TL`"YQT6YA/R3K_O#<.S"O0>:3;6U&O.B[P=OZZ]&1.G&HK21S
M/[,_QE'[.:^)?#_Q;B728M?U^75H/&%C$S:,6EBAC\N8Y+VK9BSF3Y/F^_QS
M]NV-];ZI9P75I<1W=M.@DBG@<.CJ1D,K#@@CH17R+/!'=0R0S1K+#(I5XW4,
MK`]00>HKD/#N@^*?@U>/?_"C6X](LW<RW'@_5MTNBW))RWEJ/GM'/]Z'Y<XR
MC5^@Y9Q%3DHTL3'EMHFMOFNA\7C\CG=U:+O?6SW^1]ZT<5X/\*/VM/#?CS6+
M?POXELY_A]XZFX30]8D7R[P]S9W(_=W(]AA_5!7O'K7W,*D*D5*#NGU1\C.$
MJ<G&:LT+2_G24K5J0)1110`OYTE%%`"\T?G1]VDH`7\Z2BB@!?SH_.C=24`+
M^='YTE%`!2_G24O\5`!^-'XT;J2@`HI=U&Z@!**7=2Y%`"?C0M&?>ER*`$_&
MC\:=3=U`!^-)2[J7(H`3\:2E_&C=0`E%._&D)H`/QH_&C/O1NH`9NS[4>M>6
M_&#]HSP;\%O(LM6NYM3\2W:[K+PWHT7VK4KOW6('Y$]9)"J#NU?-OB_Q'\2/
MCUO3Q=?OX%\'2]/"7A^[/VFY3TO;U<,01D&*':O."SUYF,S##X*/-5EKT75G
M=A<%7Q4K4XZ=^B/8/BA^UYH>@:M=^%_`FG/\1_&,#>7/;:=,$T_3G_Z>[S!2
M,C_GFF^3C[HZUX;J_A'7?BMJL.L_%?7%\63PR":U\/6L9@T.P8="EN23,X_Y
MZ3%CZ!>E=)X?\.Z7X5TFWTO1=/MM+TZW7;%:VD0CC0>P'ZGO6C7YQF/$&(Q5
MX4O<AY;OU?\`D?<8+)J.'M.I[TO/9>B$5`BJJJ%4#``&`!2T45\IN?1!1110
M`4444`%%%%`!1110`FZEHJGJVL6.@Z;<7^IWEOI]A;J7FNKJ01QQKZLQ.`/K
M51BYNT0;25V7*YWQM\0O#_P]L([K7-12S$S>7;VZJ9+BY?LD42@O(Q]%!KAV
M^(WBCXH?N/AWIZZ=HK\-XNURW986'K:6QP\Y]'?:G'\5=%X*^$>B^$-0EUF=
MKG7_`!/,NV?7M5<371'=4.`L2?[$85?8UW?5Z='6N]?Y5O\`/HOS\CE]I*II
M26G=[?+JSG!'X^^+'^M-Q\-_"K_\LXRK:U=I[MREH#Z#=)[H:[OP9X"\/_#[
M2VL-`TR+3X7;S)I%R\L[]WED8EI&/]YB37045E4Q,IKDBN6/9?KU;]2X4E%\
MSUEW?Z"?=I:**Y#<****`"OF_P"/7_)S'P0_Z_8__3E85](5\W_'K_DYCX(?
M]?L?_IRL*^GX:_Y&,/G^3/!SO_<I_+\SU/XV?"OQ%I/[1W@?XU^'=&D\50Z/
MITNCZKHEI(B7A@;S=LT`=E5V4SOE2P)"C'7CP:^_8?O/VA/VCM1\>ZMI.L>$
MO`M[=+?7FGZ^(4O[J0`;HHUBD?9&Q7EG((!.T'J/T(6EK]K<$]S\H4FB&UMH
M;*WBM[>)(;>)!''%&NU44#```Z`#BIJ**L@****`"BBB@#R'X3_\EJ^-W_86
MTW_TUVU>O5Y%\*?^2U?&_P#["VF_^FNVKUVDMBF%(U+13)"BBB@#XHM_^3_O
M'/\`V"I/_2;1Z^A*^?+;_E(%XY_[!<G_`*3:17T'7XUQ1_O_`/VZOU/U3(?]
MS7J_T"CFBBOCCZ0.:.:.:.:8!S1S1S10`<UP?C+X/:5XFU;^W=-N;GPOXK1=
MJ:YI)$<S@=%G0@I.G3Y9`?8CK7>4C5M3K3HOF@[/^OO^9$X1J*TE<\F3XH^(
M/ALZVOQ*TU1I@.U/%VC1,]BP[&YBY>V/3)^:/)^\.E>HZ?J%KJUE!>V5S#>6
MDZ!XKBWD#QR*>A5AP1[BIW19$97`96&"K#((KRW4/@W<^%;R?5OAKJ:>%KR5
MS+/HLZ&71[QCUW0`@PL?[\17W5JZ[T<1O[DO_)7^J^5UZ&%JE+;WE^/_``3U
M3FCFO-O#OQFMUU:WT#QGILG@OQ',=D$5Y('LKUO^G6Y&$DS_`'#M<9^[7I/-
M<M2A.B[37^3]'LS:%2-1>Z_Z\PYHYHYHYK`T#FCFCFCF@`YHYHYHYH`.:.:*
MBNKN"QMI;BYFCM[>)2\DLK!410,DDG@`>IIVYM@)>:P_&'CC0?`.DG4O$&J6
MNDV>=JO<R`&1NR(O5V/95!)]*X.?XL:QX_FDLOACID6IVP8I+XIU0-'I<1'!
M\D##W3#G[F$SU>F_\,\Z;J$$NH:[K6H:]XR.)+?Q)=$"33Y58.C6L(_=PJ&`
M.T#YAD.6!->E3PL*;3Q4N7R6K^?;\_(Y)5I23]DK^;V_X)D>*--\1_M%Z/)I
M3:*GA/P1,0S7^M6BRZK=`=&M[=P1;>TDF7'!"`\U]D?L9ZE?:Q^RW\-+S4;Z
MYU&^ET>(RW5Y,TLTA!(RSL22<`=:^>/`OC"XUH7>C:W#'8>*],"K?6J$^7*I
MR$N8<\M%)@D=U(93RIKZ`_8A/_&)GPO_`.P-'_Z$U??</U92=2G:T5:R7GUO
MUN?&9W",5"=[MWN_2VENA[I^-'XT?C2_C7VA\J)^-'XT?C2_C0`GXT?C2_C2
M<T`'XT?C3J3\:`$_&C\:-U)0`OXT?C1^-&Z@`_&C\:,^]'XT`'XT?C1NHS[T
M`&ZDHHH`*7/O1]VDH`**7FDH`7/O1NI*7F@`W4E+_#0M`!^-&<4E+_#0`;J/
MQI*5:`%R*3=244`<S\0/B!X?^%GA#4O%'BK5K?1=`T]!)=7UT3LC!8*HP`22
M695``))(`!)KY:\5?M%?$+XT1O;^!;:X^&_@V8?\C%J<*OK-[&>]M;-E+92.
MDDNY\$$1J>:]$_;RM8;S]FO5[>>!+BWEUC0HY(74,KJ=7LP5(/!!'&*^:I/A
M;KGPYD:[^&FI1P:>#OD\):Q(SZ<_<BWDY>U;KP-T>?X!7S.<8Z>&C&G2DHRD
MGJ_R\F?093@X8ARJU8N48]$=IX-^'>B>!UNI=.MY)M2O6\R^U:^E:XO;V3N\
MT[DNY^IP.P%=+7F?PV^/7ASX@S0Z=()=!\0.'VZ7J&%,X1BK/;2CY+B/*MAX
MR>!D@5Z97Y7B8UE4?UB_,^_7YGZ!1]ER)4K<OD'-%'-)_%7(=`M%%%`!12?Q
M4M`!S11S2-0`M%%)]V@!:#Q7%>-_BUH?@F^ATK%QK7B2X7=;:%I<?GWDH_O%
M<XC3_;D*J/6N9'P_\5_%1?.\?WHT30GY7PCH=PP$B^EY=##2^Z1[4]2]=T,,
M^53JOEC^+]%N_71>9SRK*_+!<S_!>K+NM?&8:EJEQHG@'33XRUR%O+N)XI?+
MTRQ;_IXN<$9'_/.,,_'0=:;I/P;;7-0M]9^(>ICQAJL+"6WL#%Y6E6+=O)ML
MD,P_YZ2EF]-O2O0M%T/3O#NEV^G:58V^FV%NNR&UM8A''&/0*!@5>JI8E4UR
MT%R^?VG\^GHOQ$J+GK4=_+I]W4`,``#`%%';B@FO/.D****`"BDSCBEH`**3
MBEH`*^;_`(]?\G,?!#_K]C_].5A7TA7S?\>O^3EO@A_U^Q_^G+3Z^GX:_P"1
MC#Y_DSP<[_W*?R_,^XZ***_;C\E"BD_BI:`"BBB@`HHHH`\B^$__`"6KXW?]
MA;3?_37;5Z[7D/PG_P"2U?&[_L+:;_Z:[:O7J2V*844G\5+3)"BBB@#XJMO^
M4@/CG_L%R?\`I-I%?05?,^K>*M'\*_M^^+FUG4K;2X[RS:UMY+N01I),UII3
M*@8\9(1L#OC'4BOIBOQSBF,EC4VM&E^I^H\/M/!I>;_0**1J6OC3Z<.:3=2\
MTFV@!>:.:.:.:`$W4O-'-'-`!S2;J7FDVT`9OB+PWI7B[2+C2M:TZVU73IQM
MEM;N,2(WX'N.QZBO./\`A"_&7PJ_>>#+UO%7AU.OAC6;D_:(%]+2[;)P.T<V
M1Q@.M>M<T<UU4\3*FN5ZQ[/;_@/S6IC.E&3YMGW6YQW@7XK:%X\FGLK62?3=
M<M1F[T/5(C;WUM[M&>J^CJ64]B:['FN5\=?#/P]\1(8/[7LV%]:G=9ZI:2&"
M\LV_O13)AE/MG![@UQO]M>._A/\`+KMO/\0/"Z=-6TV`+JUJGK/;KA9P.[Q8
M;@DH>M;^QIXC6B[/^5_H]GZ.WS,_:3I?Q%==U^J/7.:.:QO"?C+1?'6CQZIH
M&I6^JV+DKYEN^=K#JK#JK#NK`$=Q6QU-<,HN#<9*S1T1:DKIW0O-'-<CXZ^*
M.@?#X6\.I7,EQJMWQ9Z/I\1N+Z[/I'"OS$?[1PH[D5YCXB\)_%GXEQW.HW6H
MCPOH,AC9?!L5TL=U=1*#O66_B7=`SY&53>.,;ADUVT<(YI2G)1B^KZ^BZ_EW
M9A4KJ#Y8+F?9=/4[?Q1\9K*QU>;P_P"%M.F\9^*8^)-/TY@(;0^MU<'Y(1['
M+GLIKG]2^!>I?$^U>7XD>(9;V8D26VCZ,?)TVP<$%6VN";EP1UF!4Y(\L`UU
M7PIU'PO;Z2WA_0-(7PO=::!]J\/RPK#<6Y/\;`$^8&P<2J65N?F)S7=\UK*L
M\++DHKE:ZO?_`"2]/O9$::K*]1W79;?YL\ZT_P`:7_P_:VTGQI%;V]AE8+/Q
M)91^78R=E2=/^79^@&28V/1@2$'H@((R#D'O45U:PWUM+;W,27%O*I22*50R
MNI&""#P01VKSUM!UGX5EIO#T,^N^%%YE\/;MUS8KW:S9C\R#_G@QX_Y9D8"'
M#W,1MI+\'_D_P-/>I><?Q7^:.@\;>"E\3I;7]A=G2/$6G[FT_5(TW&/.-T<B
M\>9$^`&0GG`((958>[_L.[O^&2?A=NQN_L:/..F<M7CGAWQ)IGBS1XM3TB\2
M]LI<@2)D%6!PR,IY5@<@JP!!!!`->S_L/_\`)I?PP_[`\?\`Z$U?=<+RJ6J0
MGTM\MSY#B!1]R4>MSW'/O1NI**^]/C@I?QI**`%S[T;J2EYH`,^]'XTE%`!2
M[J.:/RH`-U&ZDI>:`#/O1NI**`"ES[TE.YH`;3Z910`^F_E24JT`.HIOW:2@
M!?RI5I/P%)0`[K29]J2B@!]%,HH`7OQ2_A2?A1^%`"444OX4`?/O[=7_`";C
MJ7_8<T'_`-/%G7SUXPU*Y\<ZQ/X+T6>2"V0+_P`)!JD#%3:PL,BVC8=)Y5/.
M.8T.[@LF?>_V]X)+O]F76H(;AK.675]#1+A`"T3'5[,!P"""0>>01Q7F'A7P
MKI_@W18=+TV)D@0L[R2L7EFD8Y>61SR[L226/))KX'B:4:<H2^UK;\-?D?:9
M!&4X3CTNK_Y%+Q%\.?#'BKPW;Z%J6B6ESI-LJ);6X39]FVC"&)EPT94`8*D$
M=C7"3P>.?@W!)/;W,WQ"\(0*7>WO9436+&,<DI*V$N5`SPY5_P#::O1/%GC'
M2_!>FK>:G,R^8XAM[:%#)/<RG[L44:_,[GT'N3@`FN6M_!VJ_$::._\`&L0M
MM)5A):^%8Y`\0QRKWC#B9^A\L?NU/_/0@,/C*-2:C>OK#L];ORZW\T_4^HJ1
MC?\`=_%Y=/7I8VOAY\4O#/Q4T<:CX:U:'4(@`98>4G@)&0)(VPR'TR,'J,CF
MNJKB?&WPBT'QI=P:F/M&A^(;5-EKKFCOY%Y".RE@,2)_L.&7VKFO^$_\5_"W
M]SX_L?[<T-.%\6:';L1&OK>6HRT?N\>Y/4)42H4ZVN'>O\KW^3V?Y^14:LJ>
ME5:=UM\UNCUNBJ.CZUIWB+2[?4=*O;?4K"X7?#=6LHDC=?4,#@U>YK@E"4'R
MR.J,E)704445(!15>_O[72K*:\O;F*TM(4+RSSN$CC4=2S'@#W->82?%+7_B
M/(UI\-=-CDTXDK)XMUB-DT]1T)MHN'NCUP1MCR/OFNBEAYUKM:);MZ)?/]#*
M=6-/1[OHMSN?&7CO0/A_I)U+Q!JD&F6I;8GF$EYG/1(T&6=CV502?2N!^V>/
MOBR<64=Q\-_"S\&[N45M9NT_V(SE+4'U?<_^RM;_`(.^#^E^&]6&O:K=7/BG
MQ6RD-KFK$/+&#U6!``D"?[,8'N3UKO>:Z?:4</\`PES2[M:?)?J_N,N2I5^-
MV79;_-G.>"?AWH'P_LY8-%L%@DN&\RYO)F,MU=2=WFF8EY&]V)]L5T=%%<4Z
MDJDG*;NSHC&,%RQ5D%%%%9E!1110`4444`%%%%`!1110`5\X?'K_`).6^"'_
M`%_1_P#IRL*]6\:_%[1O".I)HMM%<^(?%$R[H=!T=!-=$'HTG(6%/]N0J/KT
MKY]\??\`"977[2?P;OO%O]FV,ES?1&UTC3=THLD&HV.1).<>:YR,E551MXSD
MD_7\.8><<="I+1:VON]'LM_GL?.YU5B\)*,=7I?RUZO]#]#J***_9C\I$_BI
M:3^*EH`****`"BBB@#R+X3_\EJ^-W_86TW_TUVU>NUY%\)_^2U?&[_L+:;_Z
M:[:O7:2*844GW:,^],D6BBDVT`?#>I:#IGB;]NOX@:?JUC;ZE83:3(DMM=1"
M2-Q]FTCJI&*[;_A`/%OPJ7S/`%[_`&YX?CZ^$=<N6/E+Z6EVV6C]HY-R>A6N
M8M_^3_\`QSZ_V7)_Z3:17T'7Y'Q)B)T\=R[Q:6CU77\?-:GZ=D=*,\&GL[O5
M;]#B_!'Q:T/QM>3:8/M&C>(K9=UUH6K1^1>PC^\$)Q(GH\993ZUVE<SXX^&^
M@?$.SAAUFQ$TUNWF6M]"YANK1_[\,RD/&WT//?-<7]N\>_";C4([CXC>%DZ7
MMI&JZS9I_P!-(AA;H#^\FU_]EJ^7]C2Q'\%V?9_H^OH[?,^@YYTOXBNNZ_5'
MK.ZEYK#\'^.-"\>Z2-3\/ZI!J=INV.8CAXG'5)$.&1AW5@"/2MSFN*5.5-N,
MU9HZ8R4ES1=T'-'-)NI>:S&'-%'-'-`!S1S1S1S0`FZEI/NTO-`!S1S2?A2\
MT`>>^+/@UIVL:Q)XA\/7UQX/\6L!NU?2P`+G'1;F$_).O^\-P[,*X_3?$WQ1
M\:>(M8\$M-H?ARZT18&U/Q'8A[AYXY@S1FVMY%VQ.0C;C(SA3T#5[ES7A5K9
M^)!\>OB1J'AJ\@>>UM=)$VDWPVV]\IBFX\P`M%(,?*WS+R0RG@K[6$K.I&2G
M9\JT<M;:I;]O)Z'GUX*$HN%U=ZVZZ7/1_`OPNT#X?_:+C3[>6ZU:Z_X_-8U&
M4W%]=GUDF;DCT484=@*Z[FN:\)>/=.\7-<6JI/IFM6>/MNCWZB.ZMB>A*@D,
MA[2(61NQ/-=+S7F5W4<VZM[^?];=K'934%%<FQSGB[P-IOB];>:=IK#5;,EK
M+5K%_+NK1CUV/@Y4\;D8%&Z,I%8-EXZU+P7=PZ7XY6&**1Q%:>)K9=EE<L3A
M5F!)^S2G@88E&/W6R=@]!YJ"]LK?4;2:UNX(KFUF0QRP3('212,%64\$$=C5
M1KZ<E17C^*]'^A,J>O-!V?X/U)Z.:\X/A_7/AAF7PU'-K_A9>9/#TDN;JS7U
MLY'/S*/^>#GC^!E`"'K_``OXLTKQEI8U#2+M;J#<8Y%*E)(9!]Z.1&`9''=6
M`(]**E!P7/%WCW_S[,(U+OEDK/\`K8Y_Q+X(O+/5I_$?A*6'3]=DP;RRF)6S
MU0`8"S``[)`.%F4;AP&#J-M?0_[#N?\`ADGX7%@%/]C1Y&<XY:O+F^Z?I7JG
M[$/_`":9\+_^P/'_`.A-7WW"U252-12Z6]?Z['Q_$$%'D:ZW/<:*7^&C\*^^
M/C0_*C\J2B@!?RI*7\*/NT`'Y4?E1^%+^%`#:7\J2B@`HI?PI*`"E_*DI?PH
M`2E_*DHH`*7\*/PH_"@!****`%_"DHHH`*7\*/PI*`"BG?A2?Q4`)12_A1^%
M`!_%1^%'\5)0`4OX4?A24`?/W[=7_)N.I9'_`#'-`_\`3Q9UXIXQ\<IX<FMM
M+T^T;6O$M\I-GI,+A2RC@RRO@B*%3U<CV4,Q"GV+]O=;J3]F;6EM6CBO#J^A
MB&252Z*_]KV>TLH()&<9`(^M>0^"_`]KX/@N9FGEU36KYA)J&KW0'GW3@<9Q
MPJ+G"QKA5'0=2?S_`(FY(RI2GKOIWVW\C[/(.=PG&.FJU*7A+P(^GZDVO>(;
MM=;\4RH4-WLVP6<9ZPVJ$GRTZ9/+/@%B>`.RHK-\0>(M,\+:3/J>KWL-A8PX
MWS3-@9)P`!U9B>`HR22``37P$I3K2[O^M$C[)1C3CV7];FE7!:IX^O?$6I7.
MB^"((-0NX',5YK5T"VGV##JIVD&>4?\`/)",?QLG`-7[#X@^*GS:@MYX6\'M
MTL%8PZCJ*_\`39@<V\1_YYJ?,(^\4Y0][I>EV6AZ;;Z?IUI#8V-N@CAMK>,)
M'&HZ!5'`%=%H8?5ZR[=%Z]WY+0R]ZKMHN_5^G8\ELOV?;CP:UQJW@WQ5>:3X
MFN)3<WLEQ$CZ=J$AQD36:!$0<8#1;7&22S'.=72?C,VBZA;Z-\0],'@_5YF$
M5O?&3S=*OF[>3<X`5C_SSE"MZ;NM>GU3U;1[#7M-N-/U.SM]0L+A=DUK=1K)
M'(OHRMD$5?UOVVF(7-Y[-?/JO)_*Q*H>S_A.WET?^7J6P<X(YS7G'B3XS6RZ
MO<:!X.TV7QIXDA.R:WLI`EI8M_T]7)RD?^X-SGLM<%<_"Y+/XJ6/P_LO$FO6
M/@2\T:XU:70X+TA5:*>&(01S8\Z.!A,28U<#@`8&17N7A[PSI/A'1X-*T33;
M;2M-MQB.VM(A&B^IP.Y[GJ>];5*-##6FWSW5TME;SZ]-E]Y$9U:UTO=MHWN_
ME_F>?6/P<N_%UY#JGQ,U)/$]U&PE@T.W0QZ19L.F(2<SL/[\Q/LJUZDD:Q(J
M(H1%`"JHP`/0"G45P5,1.M;F>BV6R7HCHA3C3VW[]7ZL****YS4.:*1:6@`H
MHHH`****`"@'BBB@`HJKJFJ66BZ?/?:C=P6%C;H9)KFYD$<<:CJ68X`'UKRY
MOB5XE^)Q-O\`#G3EM=';Y7\7ZU`RVQ'<VD!P]P?1CMCXZM733P\ZJ;6B6[>B
M7S_1:F4ZL:>F[[+<[OQIX_T'X>::M]K^I16$<C>7!%@O-</V2*-06D8_W5!-
M<+N\??%C[OVGX;>%9.Y"MK=XGMU2T!'^])_N&NA\%_"'2/">I-K-Y-<^)/%,
MJ[9M>U9A+<X/5(A@+"G^Q&%'KGK7<UT>VI8?^$N9]VOR7ZO[D8\E2K_$=EV7
MZLY[P5X`T'X?Z>]IH6FQV22MYD\Q)DGN7[O+*Q+R,?5B37B7QZ_Y.6^"'_7Z
MG_IRT^OHZOG#X]?\G,?!#_K^C_\`3EI]>SP_4E4S.$IN[=_R9Y6=14,#.,59
M:?F?<5%%%?M9^3B?Q4M%%`!1110`4444`>0_"?\`Y+5\;O\`L+:;_P"FNVKU
MZO(OA1_R6KXW?]A;3?\`TUV]>NTEL4PHHHIDA12?A2T`?%-O_P`I`/''_8,D
M_P#2;1Z^@Z^?+;_E(%XY_P"P7)_Z3:17T'7XUQ1_O_\`VZOU/U3(?]S7J_T`
M\4445\>?2'`^,/@]IGB+5CKVD7=SX4\5A<+KFDX5Y0.BW$9&R=/]EP3Z$5AQ
M_%37?AW(EI\3-,CM[+(2/Q9I*,^GOV!N$Y>U8\9+;H\_QCI7K7-,DC6:-DD1
M7C<%65AD$'J"*[HXJZ4*RYE^*]'^CT.>5&SYJ;Y7^#]41V=];ZE:0W5G<175
MK,H>*>!PZ2*>A5AP0?45/S7E5[\';SP?>3:G\,]4C\-3NQEGT"Z4R:/=L>3^
MZ'-NQ_OQ8]U:K_AOXR6LVK0>'_%VFR^"_$TIVPVE\X:UO#ZVMR,)+_N_*X[J
M*<L-S+GHOF7;JO5?JKB5;E?+55G^#^9Z-S1S2<TO-<!TAS2?>I>:3F@`W4O-
M'-'-`"=32\T<T4`'->7>!?\`DNWQ2_Z]]&_]%3UZCS7E_@7_`)+M\4_^O;1_
M_14]=N'^"IZ?JCFK?%#U_0ZWQ=X#TSQDMO+<^=9ZG:$M9:K8OY5W:,>I1_0\
M91@5;HRD5S\?CC5OA^ZVOCE(Y-,R%B\56<>VV/I]JCY^SM_M\Q'U3(6O0^:Q
M/'7B)/"7@G7]<EM1?1Z7IUQ>M:EMOG".-G*9(.,[<9P>O2BC)R:HR7,GMW5^
MSZ!.*C>HG9_UNC4-Y`MI]J,\8M0GF^>7&S9C.[=TQCG->4WWQJN_&%[_`&7\
M,],BU]VF-O)XBOBT>D6SA2Q"N/FN&`4_+%\O3+BN)\,_!=M8MS<^*KM9-'N9
M;#4+?PAI<LJ:/:^=-@H8V/[WA<E2%CRS$1CK7M=C:PV.I"WMX8[>WBU,)'%$
MH5$460```X`'I79*G0PTG]M_<E_G^"]3!3JUDOLK\?\`@'E7@'1=7T/X^6#Z
MUXFU#Q%J-]X?U)KE[AA%;*T5_;1H(;=?EB4#/JQR<L:]+\4?#U=0U0ZYH-Z?
M#WB<*$^W1)OBNE'2.ZBR!*GH<AU_A9><\CIW_)PVC?\`8OZS_P"G.WKV#FGC
M:LTZ<UOR^5MWI;:P4*<7"47W?Z==SB?#OQ!:;5$\/^);(>'_`!,RDQ0F3?;7
MP`R7M92!O&.2A`=>ZXP3]#_L0_\`)IGPO_[`\?\`Z$U>,>)O#.E^+M(ETW6+
M*.]LW(;8^04<<JZ,.4<'D,I!!Y!%>R_L.KY?[)7PO7).-&C&2<G[S5]=PQ*$
MO:.*L]+KI\CYC/U**IJ3OOZGNE%+^%'X5]Z?'"4OX4?A1^%`"44OX4?A0`E+
M]ZC\*/PH`/PI*7\*7\*`&T4OX4?A0`?A24OX4?A0`?A24X?2D_"@!****`%_
M"DHI?PH`2BBGT`,HHI5H`2BBB@`I?PH_"DH`7\*/SH_"A:`#\*/PI**`/G[]
MNK_DW'4O^PYH'_IXLZ\]KO\`]NR1(?V;M3=V"QKK>@LS,<``:Q9Y)-?/4GB[
M5OB1(UKX+E^P:'DK/XIEC#J_8K91L,2G_IJP\L=A)R!^?\3TW4E2>R5[OL?:
MY!-1A-=;K0V?%GQ"@T&_CT;3+237_$\Z;X=)M6`*(>!+.YXABS_$W)P0H8\5
M6\/_``]GFU2#Q#XMNX]<\01$M;1HA6RTW(P1;QG^+'!E;+GG[JG:-KPGX-TK
MP7826VF0,'F?SKFZG<RW%U*>LDLC?,['U)X&`,``5XUK7A_6]<^.'CJ^T3Q1
M?:!JFFV^BQ6H4^=9R"9I@ZSV[?*Z\`Y!5AV8<U\A0C&IS0IRY4EJWN]4K:;+
M7H?2U'*/+*2O=[+IUZ[L^@:*\FTOXWR^&]2_L;XD:<GAB^$PMH];@<R:/=R%
M0P"S$`PL0P.R7'H&:O0/$GB[1_".DC4M5OXK6T8A(SR[3.WW4C1<M(Y[*H)/
M85QU,+4A)1:WVMJGZ-'1&M3DFT]M[Z6-FN'UKXB7%]JEQH'@^TBUO6H6\NZN
MI6(L--/_`$WD'WG'7R4RYXSL!W52^Q>)OB;SJ'VKP=X6;_EQBDV:G?+_`--9
M%/\`HR'^XA,A[LG*UVVBZ%I_AO2[?3=*LH-/L+==L5O;H$1![`?F3W)S5<L*
M/Q:R[=%ZOKZ(5Y5/AT7?K\CR#P_X5F\-_M(:=+?:O=ZUJUYX4O)+J]N3M4D7
M=KA8HA\L48R<*O/.6+$DGVZO,;__`).8T;_L4[[_`-++2O3JWQLG/V<I?RK\
MV9X>*CSI=W^@44<T5YAUA111S0`44GW:6@`HHHH`***XSQQ\6-#\#W4.FN;C
M5_$-RNZUT+28_/O9QZ[!PB>KN54>M:TJ,ZTN6"NR)SC!7D[([.O,]>^,T=[J
MUQH7@736\::]"WESM;R>7IU@W_3S=8*@C_GFFY^/NCK5#_A`_%WQ4_>^.[\^
M'=`?IX5T.Y(>5?2[NUPS^\<6U?5FKTS0=!TWPSI=OINDV%OIUA;KLBM;6(1Q
MH/91Q77RT</\7OR[+9>KZ^BT\S"]2K\/NKOU^2Z'GNE_!F3Q%J$&K_$;4E\6
MZG$XE@TM8S%I-BW;R[<D^8P_YZ2EF]`O2O4%`4````<`#M2T5S5:\ZS7,]ME
MT7HMC:%.-/9?YOU844`T5@:!7S?\>O\`DYCX(?\`7['_`.G*PKZ0KYO^/7_)
MRWP1_P"OU/\`TY:?7T_#7_(QA\_R9X.=_P"Y3^7YGW'1117[<?DH4444`%%%
M%`!1110!Y#\)_P#DM'QN_P"PMIO_`*:[:O7J\A^$_P#R6KXW?]A;3?\`TUVU
M>N^E);%,6BD_BH]Z9(-2T44`?%-M_P`I`O'/_8+D_P#2;2*^@Z^?+?\`Y2`>
M./\`L&2?^DVCU]!U^-<4?[__`-NK]3]5R'_<UZO]`I&I2:0\]*^./HP6EYI-
MU+S3`.:R_$GAC2?&&CSZ5K6G6VJZ=.,26]W&'0^AP>A'8CD=JU.:.:N,G3?-
M%V8FE)6:/)/^$4\:_"CY_"-U)XR\-)R?#>L7.+VW7TM;MOO`=HYL],!Q75^!
M?BIH'Q`:XMK">6SUFT_X_-$U*(V]]:G_`&XFYQZ,,J>Q-=AS7)^.OA?H'Q"6
MWDU.U>#4[0YL]7L)3;WUHWK%,OS#_=Y4]P:[?;0KZ5EK_,M_FMGZZ/U.;V<Z
M7\-Z=G^CZ'5K2UY+_P`)%XX^%/R>);67QUX93IKFEVX&I6R>MS:KQ*!WDAYX
MR8^]>A>%?%VC>.-&AU70-3MM6TZ7A9[:0,`>ZGNK#NIP1W%8U,-*FN9:Q[K;
M_@/R=C2G5C/W7H^SW_X)L<T<T<TGW:Y386CFCFCF@!/O5XCIO@/0/&?QZ^)3
MZSID5[+;VND"&8EDDBS%-G:ZD,N<#H>U>W\UY=X%_P"2[_%/_KVT?_T5/7=A
M92C&I*+L^7]4<M>*E*"DKJ_Z&C-X)\1>$_\`2/">O7%]"G)T+Q%</<PR#TCN
M6W31-Z%C(H_N=ZQ_'WC:T\8?`_XD*L$VFZI8Z)?PW^E7@"SVDAMI"`P!(92.
M5=258<@UZQS7C7[3WA*XNOAIXF\1Z*4M];L]&O+>XW<+=6+Q/YL+^NT$R(>S
MKCHS9Z<'55:O!5-[JS^:W[^IG7BZ<).&UGI_D=/I/_('T[_KRT;_`-'FMJ/_
M`)#DG_85_P#;*L72?^0/IW_7EHW_`*/-;4?_`"&W_P"PK_[9"N>KN_F5#9'E
MNIZMJ&C_`!VT6XT[1;C7I?[#UA7M;6:&*0+_`&G!E@9713T`QN'6O3?#/Q#T
MGQ-J$FE[;K2=<B3S)-(U2$P7(3.-Z@Y61,\;XV9<\9KAM-_Y.$T?_L7]:_\`
M3G;UO?&+4?"T>GV-AK$]R/$,TN_0X-'B,^K?:0,*UI$@+LW8\;""0_RDBO1J
M4U7]E2Y6VXZ6NWN^ASPDZ49U')))O?;IU/0F^Z?I7J7[$/\`R:9\+_7^QH__
M`$)J\<^&?[.?Q0^+>E:?<?%'4?\`A`-$\E1/H/A^;&IWYQR9[D$BU1NOE0EG
M`)!E%?6W@WP?H_@'POIOAWP]I\>EZ)IL*V]I:0Y*Q1CH`223]2223DU]UD66
M5<OC-U;7E;3T/C,XQU/&2C&G>T;Z^IT/\-)2_A1^%?5GSPE*M'X4E`"_A24O
MX4E`!12_A24`%%%+^%`"4OW:2E_"@!*7\*/PH_"@`W4E%%`!1110`O\`#244
MOYT`)12[J/QQ0`<4<4;J,^]`!Q24^F_B:`$I>*,^])0`O%'%&?>G4`-XHXI*
M7\:`/G?]O*SBOOV:]8MKB%;BWFUG0HY(9%#(ZG5[,%2#P00<8-<#'&D,:QQJ
M$10%55&``.@`KT/]NH2_\,V:Y-'%-,EKJ>C7D_D1M(T<,6J6LDLA503M1$9B
M<<!2>U>8:+K6G^(M+M]2TJ^M]2T^X7?#=6LHDCD'J&'!K\\XJC+]VUMK^A]K
MP]*/+-/>Z+U>0Z+_`,EK^)7_`%R\._\`HR:NEOOB%?:QJEUI7@W2H]<N;20P
MW>IW<Y@T^UD'WHS(%9I9!W2-2`>&9#7#^!H]8A^+?Q'&MW5C=WY7P^2^G6SP
M1*OF387#R.21_>R,^@KY/#TI0IU'+3W=NNZZ?YGTM6HI2@H]]^FQZ'J.GVNJ
MW]S9WMM#>6D^J>7+;W"!XY%-B,AE/!'L:\CU[P1=_!VUN/%G@Z:WEL-%M]2O
M6\.ZRIFMX8(GS(ME+@R6K,JCY5S&2HRHZU[(W_(<;_L+C_TB%<A\6O\`DD_C
M3_L!:]_)JO"5I1J1A]EV371W:7Z[[DUH1<7+JKV?7N>DZ/J(U?2+&_5#$+J"
M.<(3G;N4'&?QI=4U2QT6SDO-1O+>PM(QE[BZE6.-![LQ`%<%'XQO+30?#7AW
MPW;1:AXFNM+@FQ.3]GL(-@'VBX(YQD$*@^9R"!@!F72T?X3Z5#>1:GK[/XMU
M]3N&HZLHD$+?],(?]7`/]P`G^)F/-<DJ,:;;J.RZ+J]?P7F;1J2EI!7?5]#C
M=)\9Z#XR_:2TR30]5L]6B@\*WJR36<PEC!-W:D?,N0?P->T5YA?<?M+:(`,#
M_A$[[C_M\M*]/K7&V_=\NW*OS8L/?W^;>[_0****\PZPHHHH`***AO;VWTVT
MFNKN>.UM85+R33.$1%'4ECP![T?%H@)JPO&'C;0O`.DMJ6OZG!I=F"$5IF^:
M1ST1$&6=CV502?2N#D^*VM_$.1K/X::9'=V.2DGBS5D9-.C[$VZ</=,.?N[8
M\_QUM>#_`(.Z9X?U9=>UF[N?%OBS!!UK5L,\(/5;>,?)`GL@!]2:]#ZO&CK7
M=O[JW^?1?/7R.7VLJFE-7\WM\NYA_P!I>//BRNW38;CX<^%GZW]U$K:O<I_T
MRA.5M@?[TFY_]A>M=IX'^&V@?#RTGBT:Q$=Q<-YEW?W#M-=W;_WYIG)=S]3@
M=L5T]%9U,3*4>2FN6/9?J]W\_D7"BHN\G>7=_IV"BBBN,W"BBB@`HHHH`*^;
M_CU_R<Q\$/\`K]C_`/3E85](5\X_'G_DY?X(_P#7['_Z<M/KZ?AK_D8P^?Y,
M\'._]RG\OS/N&BBBOVX_)0HHHH`****`"BBD^M`'D?PG_P"2U?&[_L+:;_Z:
M[:O7:\B^$_\`R6KXW?\`86TW_P!-=M7KM)%,3;2T44R0HHHH`^*+?_D_[QS_
M`-@J3_TFT>OH2OGRW_Y2`>./^P5)_P"DVD5]!U^-<4?[_P#]NK]3]5R'_<UZ
MO]`HHI"1Q7QQ]&+S1S2+2TP#FCFCFD6@!>:.:.:.:`$Z&O._%7P;L]0U>;Q!
MX8U"?P;XIDYDU+35!BNB.@NK<_)./<X<=F%>B+2UM3K3HN\';]?5;,SG3C47
MO(\HM?B_J7@>YBT[XG:9%H>]A'#XDL"TFD7!)P-[GYK9C_=E^7T<UZG!/'<P
MQS0R++%(H9)$8,K`\@@CJ*2ZM8;ZUEM[F&.XMY5*212J&5U/!!!X(/I7EDWP
MFU;X?S27WPRU.+3+<L7E\+:F6DTN8]3Y)&7M6//*93/5*Z_W.)_N2_\`)7^J
M_%>AA^\I?WE^/_!/6.:1:\_\(_&33M:U:/0-?L;GP=XK(XT?5"!]HQU:VF'R
M3K[H=WJHKT&N2I0G2=IJW]=.C.B%2-17BPYKRSP/(B_'GXHH64.UMH^U2>3^
MZGZ5ZE]ZO$;#P%H'C7XY_$\:SI=O>RPVFD"WNBNVXMB8ICNAE&'C;(!RA!X'
MI77A.5QJ<^UOU1A7OS0Y=[_H>W\UQ'QP_P"2+^//^P#J'_I-)2>"->U#3=6N
M/!_B"Y:YU6TC,]AJ$@`.IV>0!(<8'FQDJD@'<JV`'`#OCC_R1;Q__P!@#4/_
M`$GDHH4W3Q4%YKYJZU'.:E2F_)E?2?\`D#Z=_P!>6C?^CS6U'_R&W_["O_MD
M*Q=)_P"0/IW_`%Y:-_Z/-;4?_(<D_P"PK_[95%3=_,F&R."TSX?^)OB7^T9H
M.C>&-?M/#$IT#6I;S4Y[3[5+%;C4[<-Y$9(4REB@!?*@;C@D`'[2^$/[//@S
MX++/<Z/8S:AX@O%"W_B35Y?M6I7GL\S<A?2-`J#LHKYT_9U_Y.XL?^Q/UW_T
M[V=?;GI7ZODU.'U2G425[;]=V?GF:U)O$3IW]U/;IL+12[J,^]?0'BAQ24JT
MN10`G%'%&ZDH`**7/O1NH`2EXH_&C/O0`<4E+GWH_&@`XHXI*7/O0`E+Q1^-
M&Z@`XI*=D4GXT`)12_C1NH`2E_.C\:%H`2ESS1^-+^-`#:***`"EW4OXTGXT
M`)12_C1^-`!GFA:/XJ/QH`2E_.E_&D_&@!O#*<]*^:/B]^Q;I/B3^U]7^&^M
M3_#'Q/J"/]I;3$SIMZ[`@M-:@@+(?^>T120$Y);I7TOT[XHQGOFL:E.%6/+-
M)KLS2%25-\T'9GY]V.M7'P5;3/!GC[PU'\/WC`M-.O8'\W1+_'0076`%<]?+
MF"2<_P`76L/1>?C5\2".1Y?AW_T9-7Z%^(O#NE>+M%NM'UO3+75]*O(S%<65
M]"LT,JGLR,""/J*^`Y/A?H7PA^/_`,3_``]X:CN;715B\.SP6=Q=27"VP>2<
MF.,N2RQ@]%R0,X&!@5\/F>4TL'3J8BE)V>C3UW:V>Y]=E^95,54A1J+5=5IL
MCJ&_Y#C?]A<?^D0KD?BY_P`DI\:_]@+7OY-77-_R'&_["X_](A7(?%K_`))/
MXU_[`6O?R:OC<+_'AZK\T?4U/@GZ/\C5^!_A*3PUX!T^YOY4N]<U2"*\U"[4
M<,YC4)&N>=D:!44>BYZDUZ#S6+X+_P"1-T'_`*\+?_T6M;$CI%&SNP1%&69C
M@`#N:XL1)U*LI/>[_,WHQ4*<;=CS.]_Y.8T7_L4[W_TLM*].KQ71_&FC^,OV
MD-,DT6\-_;0^%;Y?M,<3B&3-Y:\QR%0LB\'YD+#WKVJNK&Q<(THR5GRK\V98
M>2ESM.ZN_P!`I/NT;:6O-.L*.:Y'QW\5-!\`/;VU]/+>ZS=_\>>B:;$;B^NC
M_L1+SCU9L*.Y%<E_PB?C7XK?O/%MY)X-\-/T\-Z/<_Z;<+Z75VOW0>\<..N"
MYKKIX9N//4?+'N^OHMW^7F82K)/D@N:7Y>KV-7Q+\9;6'5Y_#_A+3IO&GB>(
M[9K.Q<+;69];JY/R1?[OS.>RFJ%E\';[QE=0ZG\3-4C\1S1N)(=`M%:+1[5@
M<C]T>;AA_?ER/15KT#PSX6TCP;H\&E:'IMMI6FP#$=M:1A$'J>.I/<GD]ZU:
MUEB8T_=PZMY_:_X'R^\GV+EK4=_+I_P1L<:01I'&BQQJ`JHHP`!T`%.YHHKS
MSI"BBB@`HSFBB@`HHHH``:***`$^]7SA\>?^3E_@A_U_1_\`IRT^OI"OF_X]
M?\G+?!'_`*_4_P#3EI]?3\-?\C&'S_)G@YW_`+E/Y?F?<=%%%?MQ^2A1110`
M4444`%)NI:*`/(?A/\OQJ^-W_86TW_TUVU>O5Y%\)_\`DM7QN_["VF_^FNVK
MUVDBF%)]VEHIDA1110!\4V__`"D`\<?]@R3_`-)M'KZ#KY[M_P#E(!XX_P"P
M7)_Z3:17T)7XUQ1_O_\`VZOU/U7(?]S7J_T"D:EHKXX^C$W4O-)NI>:8!S1S
M1S1S0`FZC[U+S1S0`<TFZC=0U`"\T<T<T<T`8GB[P7H?CO1Y-*\0:7;ZK8N=
MWE3KG8PZ,C=48=F4@CL:\_\`['\=_";YM&GG^(7A9.NEZA,%U>T7_IA<-A;@
M#LDN&Z`.>E>M;J7FNNEB907(]8]GM_P'YHQG2C-W6DNZ_K4Y7P+\2M`^(5O.
M=)O#]LM3LO--NHS!>6;_`-V:%L,A]R,'L37,>!?^2[?%'_KVT?\`]%3UO^.?
MA1H7CNX@O[B.?3-?M1BTUS2Y/L]];^PD'WE]4<,I[BO--&^"'Q%;QEXCN=:^
M($,>CZK':Q3WFBV?V;4KQ(%=55G.4@)#G<T8)/;97?2CAG&;4^6ZV=WU3T:6
MOX'+4=:,H)QYK/=>G6^QN_&CQEH]Q<6NAZ+]JUCXAV4JWFF6FBQK-/9R8QNN
M"2$BA924<2,NY6..<$<Q\6O`/BKQA\*O&6M>/=9\A+71KRYM?#.@RO'90NL#
MLC3R\/<L"`<';'D?</6O:/!O@70?`.D_V=H.EPZ;;%M\GE@F29SU>1SEI&/=
MF)/O6/\`'#_DB_CW_L`ZA_Z325IAL5&%6G3HK9K5[ZM7MV7X^8JE%RA*<WT>
MBV^?<@TG_D#Z=_UY:-_Z/-;4?_(;D_["O_MD*Q=)_P"0/IW_`%Y:-_Z/-;49
M_P")V_\`V%?_`&R%<%3XG\S:&R+?[.?_`"=Q8_\`8GZ[_P"G>SK[=_BKXB_9
MS_Y.WL?^Q/UW_P!.]G7VWW-?K62_[C2^?YGYQFG^]3^7Z#OSI*7=25[AY(4N
MZDI=U`"4OYT?C1^-`!^='%&>>M&?>@`_.C=1ZT?C0`E%%+NH`/SI*7=1^-`!
M^=&<4E+NH`2BE_AHW4`)2[:/QI*`"EVT?C1^-`"4444`%%%+^-`"444OXT`.
MIOY4E%`"_C0M'XTE`#Z912_C0`E.[TVB@!&Z5\.?%3_DZ;XG?]>7AG_T.>ON
M-NE?#GQ4_P"3IOB=_P!>7AG_`-#GKY[/O]QG\OS/9R?_`'N'S_(B;_D.-_V%
MQ_Z1"N0^+7_))O&O_8"U[^35US?\AQO^PN/_`$B%<A\6O^23^-?^P%KW\FK\
MPPO\>GZK\T?H53X)^C.B^$7C/0O&G@/1[G0]4M]2C@M88)A"_P`\,BH`4D4_
M,C#'1@#69XF8_%#Q/+X4@);PWICJVOS*?ENI<!DL`>X(*O+_`+)1/XVQ07X/
M:3XHT'0==TVYN?"WBM-.MUCU[22(YF`C7"S(04G3_9D!]B.M9/A?Q=J/P)TN
M#0_&^DK'H<3LR^,-)62:TF=V+-)>(2TD$C,Q+.2Z$L3N'2M_9TY3E.@[RULG
MNM=UT=NEM?(R4Y*,8U%:/5K;IH^QN74:0_M):%'&JHB>$KQ551@`"\M,`"O4
M*\EFUBPO/V@M"U*"]MY].?P??3+>1RJT31_:[0[@X.-N.^<4^Z^+^I^.+B33
M_ACID6N!6,<WB34"T>DVY'!V,/FN6']V+Y?5Q4U\/4J>RTT4=6]$M7NV53JP
MAS:[MV2U;T1W_BKQ=HO@G1YM6U_4[;2M/BX:>YD"@GLH'5F/91DGL*\]_P"$
MB\<_%?">&K:7P+X9?KK>J6X.I72>MM:MQ$#V>;GG(C[UK>%O@U8Z?K$/B#Q+
MJ$_C+Q4G*:GJ:@16A[BUMQ\D`]QECW8UZ)7-[2CA_P"&N:7=[?)=?5_<;<M2
MK\?NKLM_F^AR?@7X7Z!\/DN)-,MGFU.[YO-6OI3<7MVWK+,WS-_N\*.P%=91
M17'4JRJRYIN[.B,8P7+%6044GW:6LB@HHHH`****`"BBB@`HHHH`****`"OF
M_P"/7_)S'P0_Z_8__3E85](5\W_'K_DYCX(?]?L?_IRL*^GX:_Y&,/G^3/!S
MO_<I_+\S[CHHHK]N/R4****`"BBB@`HHHH`\B^$__):OC=_V%M-_]-=M7KM>
M0_"?_DM7QN_["VF_^FNVKUZDBF%%%)]VF2+1110!\46__*0#QQ_V"Y/_`$FT
MBOH2OGRW_P"4@'CC_L&2?^DVCU]!U^-<4?[_`/\`;J_4_5,A_P!S7J_T"BBD
MVU\<?2!^M&ZEYI-U,!>:.:.:3Z4`+S1S2;J/O4`+S1S1S2;J`%YI/Y4O-'-`
M!S1S2$TO-`!S1S2?=HSCB@`//2N)^.'_`"1;Q]_V`=0_])I*[?FN(^.''P7\
M?_\`8!U#_P!)Y*[,)_O%/U7YHQK?PY>C_(@TG_D#Z=_UY:-_Z/-;4?\`R&W_
M`.PK_P"V0K%TG_D#Z=_UY:-_Z/-;4?\`R&W_`.PK_P"V0JJF[^9E#9%O]G/_
M`).WL?\`L3]=_P#3O9U]M]S7Q)^SG_R=O8_]B?KO_IWLZ^V^YK];R7_<:7S_
M`#/SC-?]ZG\OT%HI=U)7N'DA112\4`)3Z93Z`"F4NZC[U`"4^F4NZ@!****`
M'=*3BC=24`+^-'%'%)0`444O%``M"T?E1MH`2BBEVT`&VDI=M'Y4`)12[:-M
M`"[13:?3?RH`2EVT;:7:*`$Z&DI=M'W:`#;24NVEVB@!/X:2EVT;:`#%?#7Q
M5_Y.F^)W_7EX9_\`0YZ^Y?RKX:^*O_)TWQ._Z\O#/_H<]?/9[_N,_E^9[.4?
M[W#YD+?\AQO^PN/_`$B%<A\6O^23^-?^P%KW\FKL&_Y#C?\`87'_`*1"N0^+
M7_))_&O_`&`M>_DU?F&%_CP]5^:/T*I\$_1G=^"_^1,T'_KP@_\`1:UL,BR*
M5=0RL,$$9!%8_@O_`)$W0?\`KPM__1:UM5Y]3XY>K_,Z:?P+T/)+K]E?X<W7
MBQ=<;1Y(X]CK)H\-PZ:;*6=7+-;@[3ED4E>$)`)4D`UZM;6L-E;1V]O%'!!$
MH2.*)0JHHX``'``]*EHJZF(JUDE4DW;:[%"E3IMN$4K]@HHHKG-0HYHHH`.:
M***`#FBBB@`HHHH`****`"BBB@`HHHH`*^;_`(]?\G,?!#_K]C_].5A7TA7S
M?\>O^3EO@C_U^I_Z<M/KZ?AK_D8P^?Y,\'._]RG\OS/N.BBBOVX_)0HHHH`*
M***`"D_AI:*`/(OA/_R6KXW?]A;3?_37;5Z[7D7PG_Y+5\;O^PMIO_IKMJ]=
MI(IA12?C2TR0HHHH`^*+?_D_[QS_`-@J3_TFT>OH2OGVV_Y2`^.?^P7)_P"D
MVD5]!5^-<4?[_P#]NK]3]3X?_P!R7K_D%%%%?''TH<TG\5+S1S3`.:.:.:.:
M`#FBCFCF@`YHYHYHH`.:.:.:.:`#FCFCFD:@!>:.:.:*`#FN)^.'_)%_'_\`
MV`=0_P#29Z[5JXGXX?\`)%_'_P#V`=0_])Y*Z\)_O%/U7YHQK?PY>C_(@TG_
M`)`^G?\`7EHW_H\UM1_\AR3_`+"O_ME6+I/_`"!]._Z\M&_]'FMJ/_D-O_V%
M?_;(5=3=_,RALBW^SG_R=O8_]B?KO_IWLZ^W.I-?$?[.?_)V]C_V)^N_^G>S
MK[<P,U^M9-_N-+Y_FS\XS3_>Y_(*7;24NVO=/)$HHI=M`"4NVC;1MH`2BGTW
M;0`?PTE+MIU`#**7;1MH`2GT4W&:`$HI=M&V@!**7;1MH`2BBE_"@!*7\J/P
MI*`%^]24NVC\*`$HI?PI*`"E_*C\*/PH`2BEVT?A0`?Q4E+_`!4`4`)112_A
M0`?E24NVC\*`&MTKX<^*G_)TWQ._Z\O#/_H<]?<C=.E?#?Q4_P"3IOB=_P!>
M7AG_`-#GKY_/?]QG\OS/8RC_`'N'S_(A;_D.-_V%Q_Z1"N0^+7_))_&O_8"U
M[^35V'_,<;_L+C_TB%<?\6O^23^-?^P%KW\FK\OPO\>'JOS1^AU/@GZ,[WP9
M_P`B;H/_`%X6_P#Z+6MFL;P5_P`B;H/_`%X0?^BUK9KS:OQR]7^9T4_@7H`-
M%%%0:B?>I:**`"CFBB@!/NTM%%`!12-2T`%%%%`!1110`4444``-%%%`!7SC
M\>O^3EO@E_U^I_Z<M/KZ.KYO^/7_`"<M\$?^OU/_`$Y:?7T_#7_(QA\_R9X.
M=_[E/Y?F?<=)]ZEHK]N/R41:6DQS2T`%)NI:3;0`M%)MI:`/(?A/_P`EJ^-W
M_86TW_TUVU>O5Y%\)_\`DM7QN_["VF_^FNVKUVDMBF%)]VEI-M,D6BBB@#XI
MM_\`E(!XX_[!DG_I-H]?0=?/=O\`\G_>.?\`L%2?^DVCU]"5^-<4?[__`-NK
M]3]4R'_<UZO]`I"*6BOCCZ01:-U&VEYI@)C/-"TM'-`";J7FD:EYH`3^*C=2
M\TGW:`%YHYHYHYH`0FC[U+S1S0`<TC-BEYHYH`.:XCXX?\D7\??]@'4/_2>2
MNWYKB/CA_P`D7\?_`/8!U#_TGDKKPG^\4_5?FC&M_#EZ/\B#2?\`D#Z=_P!>
M6C?^CS6U'_R&W_["O_MD*Q=)_P"0/IW_`%Y:-_Z/-;4?_(<D_P"PK_[95=3=
M_,RALBW^SG_R=O8_]B?KO_IWLZ^W`OS&OB/]G3_D[BQ_[$_7?_3O9U]N!?F-
M?K>2_P"XTOG^9^<9I_O4_E^@4NVC\*-M>X>2.IE+MH_"@`VTZF_A1MH`2EQF
MC\*/PH`-M)3OPI-M`!MHQS1MH_"@!**7\*/PH`-M)2_A1^%`!]ZC;1MH_"@!
M***7'-`"4OW:/NTE`"[:-M)3OPH`;113Z`"F_A1^%&V@!*?2-3:`%_BI*7^*
MG4`)M%)C-)10`4[:*;3Z`(VZ5\.?%3C]J;XG?]>7AG_T.>ON-NE?#GQ4_P"3
MIOB=_P!>7AG_`-#GKY_/?]QG\OS/8R?_`'N'S_(B_P"8XW_87'_I$*Y#XM?\
MDG\:_P#8"U[^35US?\AQO^PN/_2(5R'Q:_Y)/XU_[`6O?R:OR_"_QX>J_-'Z
M'4^"?HSO?!?_`")V@_\`7A!_Z+6MFL;P9_R)N@_]>%O_`.BUK9YKS:OQR]7^
M9U4_A7H%%%%06%%'-%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`5\W
M_'K_`).8^"'_`%^Q_P#IRL*^D*^;_CU_R<M\$?\`K]3_`-.6GU]/PU_R,8?/
M\F>#G?\`N4_E^9]QT445^W'Y*%%)NI:`"BBDW4`+1110!Y%\*?\`DM7QO_["
MVF_^FNVKUVO(OA/_`,EJ^-W_`&%M-_\`37;5Z[213"BBDW4R1:***`/BJV_Y
M2`^.?^P7)_Z3:17T%7SW;_\`*0#QQ_V"Y/\`TFTBOH2OQKBC_?\`_MU?J?J?
M#_\`N2]?\@HHI"*^./I0^]2\T<T<TP$:C[U+S1S0`<T<T<T<T`'-'-'-)NH`
M7FDW4O-'-`!1S1S2?>H`-U+1S1S0`<UQ'QP_Y(OX_P#^P#J'_I/)7;\UQ'QP
M_P"2+^/O^P!J'_I.]=>$_P!XI^J_-&-;^'+T?Y$&D_\`('T[_KRT;_T>:VH_
M^0V__85_]LA6+I/_`"!]._Z\M&_]'FMJ/_D.2?\`85_]LJNIN_F8QV1;_9S_
M`.3N+'_L3]=_].]G7VXOWJ^(_P!G3_D[BQ_[$_7?_3O9U]M]S7ZWDO\`N-+Y
M_F?G.:_[U/Y?H/VBD]Z/PI*]P\D=M%&T4GX4E`!2[:2EVT`+M%-HIVT4`(.:
M7:*3;24`+]ZDHHH`=M%-HHH`*7;1MH_"@!**7^&C;0`;:2BB@!=M)110`NVC
M\Z2B@!?XJ-M'YTO2@!-M'YTZF4`+MH:DIV10`F.:-M'YTE`!2[:=3*`"E^[2
M44`+BOAKXJ_\G3?$[_KR\,_^ASU]R_G7PU\5?^3IOB=_UY>&?_0YZ^>SW_<9
M_+\SV,H_WR'S_(B;_D.-_P!A<?\`I$*X_P"+7_))_&O_`&`M>_DU=A_S'&_[
M"X_](A7'_%S_`))/XS_[`6O?R:OS#"_QX>J_-'Z'4^"?HSO?!7_(G:#_`->%
MO_Z+6MFL;P5_R)N@_P#7A!_Z+6MFO-J_'+U?YG5#X5Z(3\*6BBH+"BBB@`HY
MHHH`.:***`"BBB@`HHHSB@`HHHH`****`"BBB@`KYO\`CU_R<M\$?^OU/_3E
MI]?2%?-_QZ_Y.6^"/_7ZG_IRT^OI^&O^1C#Y_DSP<[_W*?R_,^XONTM%%?MQ
M^2B?A0U+10`44BTM`!1110!Y#\)_^2U?&[_L+:;_`.FNVKUZO(OA/_R6KXW?
M]A;3?_37;5Z[213"BBBF2%%(U+0!\46__)_WCG_L%2?^DVCU]"5\^6W_`"D"
M\<_]@N3_`-)M(KZ#K\:XH_W_`/[=7ZGZID/^YKU?Z!1117QQ]('-'-'-%,`Y
MHYHYHYH`.:.:.:.:`#FCFCFCF@`HHYHYH`.:3;2\T<T`'-'-'-'-`!S7#_'#
M_DBOC[_L`ZA_Z325W'-</\</^2*^/O\`L`ZA_P"DTE=F#_WFGZK\T8UOX<O1
M_D0Z3_R!]._Z\M&_]'FMJ/\`Y#DG_85_]LJQ=)_Y!&G?]>6C?^CS5O6/$&F^
M%YKO4M6OK?3-/M]3WRW5U((XT'V(=2?R_&M91<IM1W_X)A%J,+L=\%_%VB^$
M_P!K;01K6JV6E'4?#6MV%D;V=8A<7#:K:NL2%B`7*HY"]3M.*^\5RS'BOS!\
M,:'!\:?'C:UJ'A:2;P-'I6H:?'-K5N$&HO/>Q3I)%"_SA`D>0[!3DC;TS7KO
M@_Q5\2/@-Y<?AB^D^('@Z/@^%=?NS]MM4]+*];)(`Z13[A@8#I7Z#EN:X;"T
MX82L[-+?I=MZ/LSX_,,MKXB<L135T^G72VJ[GW)17EWP?_:)\%_&I9[;1+V:
MPU^S4&^\-ZO%]EU*T_WX6.2OI(A9#V8UZEFOL(R4E=.Z/E6G%V8E+MH:C\ZL
M0E%%%`"_G24OYTE`!2[:2E_.@!*7^*DHH`7;1]*2B@`I=M)2_G0`E%/IE`"K
M244OXT`'XTE+^-'XT`)2_C1^-'XT`'XTE%+^-`"4444`+ZTE+^-)0`OXT;J,
M^]"T`)12_C1^-`!^-)12K0`UNE?#GQ4_Y.F^)W_7EX9_]#GK[C;I7PY\5/\`
MDZ;XG?\`7EX9_P#0YZ^?SW_<9_+\SV<G_P![A\_R(O\`F.-_V%Q_Z1"N/^+7
M_))_&O\`V`M>_DU=>W_(<;_L+C_TB%<A\6O^23^-?^P%KW\FK\OPO\>'JOS1
M^A5/@GZ,[WP7_P`B;H/_`%X0?^BUK9K%\%_\B;H/_7A;_P#HM:VN:\VK\<O5
M_F=4/A7H@HHHJ"PHHYHYH`***.:`"BD_AI:`"@FBB@`HHHH`****`"BBB@`H
MHHH`*^;_`(]<_M+?!'_K]C_].6GU](5\W_'K_DY;X(_]?J?^G+3Z^GX:_P"1
MC#Y_DSP<[_W*?R_,^XZ***_;C\E"BD_BI:`"BBB@`HHK(\4>+M$\$:--J_B'
M5[+1-,A_UEW?SK#&OH-S$#)[#J:`/./A+_R6KXW?]A;3?_37;5Z]7RM\)/VD
MOAPWQF^*<LOB:*RM-;U73_[/O;ZWFMK:<KI\$9432(J*VY3@,06&",@@U]4;
M@R@@Y!Z$=ZSC)26C-)1<7JA:3^*EHK0S"BD^]2T`?%-O_P`I`/''_8,D_P#2
M;1Z^@Z^?+?\`Y2`>./\`L&2?^DVCU]!U^-<4?[__`-NK]3]4R'_<UZO]`HHH
MKXX^D$6EYHYI-M,`VTO-'-'-`!S1S1S1S0`<T<T<T<T`)MI>:.:.:`$_&EYH
MYHYH`3;2\T<UQ'QC\%ZYXX\$W-AX<UZ\\.ZW$ZW%M<6EPT(E9<_N9&3YA&X.
M"5Y!P><8.M&*J34).R?7L1.3C%R2N^QV_-</\<./@KX__P"P!J'_`*3R5YEX
M*^'/AKXD>'6NY;CQ7/K>GSFVU;0]8\3WS2P3J/GA;$P'.0R./E8;3T)K3C_9
MV^'%PJJWAZVNA/(7L[K4GEN<2`G=;S+(YY&&'.#@$<,N3ZT:.'PU9.<W>+7V
M>S3[G%*K5JTVHQ5FGU[Z=C*B^*UUXDM;31?AWI:^*-5%C8QG4II?)TFVF@+2
M-&\__+1Q\O[N+<>N2N#6A\&?!^E?$3=XK\6W5QXC\9V=T8[W3-2B$4&C7:@*
MT<5J"44@!=LI+,R[6#<UZ#8V.GZ3I0LK>S32]&B81R6=N`@TN48(=`!@1]#D
M#`R&QM+8Y?QGX;UG2O$!\8^%X%?QA80B/4M+0[(?$-BIX`["9>2C=5;*'*L#
M71[:%12ITER7V=]?1OHGY6\SG]G*+4Y^];IT]4NK1Z[MKB_&_P`6]#\$WL.E
M'[1K7B.X7=;:#I,?GWDH_O%0<1I_MR%5'K7$Z#XM\6_'ZQ^U^'YV\"^#6D>%
M[]C'+J]R48JZ)'\R6N"""7W.,?=7K7HW@CX=Z!\/;.:#1;!8);AO,NKV9S+=
M73]WFF8EY&]V/';%<#HPPK_VC67\J_5_Y7?H=D:DZRO2T7=_HCQ3XD>%?&&M
M-H'Q`\275MX9U'1-9TPZ3I.BD-/;B6^@B?S[W&]R4D<&./:G3)?%?J@JC=G'
M-?GY\>/^2>K_`-AK1O\`TYVM?H)Z\U^C\/5I5\,V]$FTDMDK(^%SNFJ=>-MV
MM7WU'_G1^-)17U1\Z%%%+^-`!^-)110`OXT?C24O\-`"44OXT?C0`?C2444`
M%+^-)10`4444`%+GWH_&DH`7/O2444`+NH_&C=24`+GWIU,I=U`"Y%&12?E1
MNH`/QI<BFTOY4`+GFC(I-U"T`+^-&12?E1NH`/QIU,I=U`",W%?#?Q4_Y.F^
M)W_7EX9_]#GK[D9N*^&_BI_R=-\3O^O+PS_Z'/7S^>_[C/Y?F>SE'^]P^?Y$
M+?\`(<;_`+"X_P#2(5R/Q:_Y)/XU_P"P%KW\FKKF_P"0XW_87'_I$*Y'XM?\
MDG\:_P#8"U[^35^7X7^/#U7YH_0JGP3]&=WX+_Y$W0?^O"W_`/1:UM5C>"_^
M1.T'_KPM_P#T6M;->;5^.7J_S.N'PKT04445!04444`%%%%`!1110`4444`%
M%%%`!10310`4444`%%%%`!7S?\>O^3F/@A_U^Q_^G*PKZ0KYQ^/7_)RWP1_Z
M_4_].6GU]/PU_P`C&'S_`"9X.=_[E/Y?F?<-%%%?MQ^2G)^)OBEX<\(^-/"O
MA75;\6VL^)FN$TR$KQ*T*!G!/1>&`&>I.!S765\=^-+23X[?M(>/]#M+>Y63
M1M&BTS0_$$$$C1Z3JMO)%>^8SA=B[I'C0_-N/V=EQAJ^D/@_\0A\3_A]IFN2
M6_V'4B'MM2L&/S6=[$QCN(2/]F16`]1@]ZE.[*:L=I1115$A7RMX)LX?C7KL
MWQ.\11KJ<3W4\7AFPN!O@TVRCD:-)D0\>=+L\QI.2`RJ"`.?JC;D8KY7^`.H
M6?AWP`G@^^NX+?5_"EW<Z)=6\LBJX\F5A&^"<[7B,;@]PU?(<35*\,(E1;2;
ML[=K?DSZCA^G1GB6ZFZ5U?N-\#:39:W\0OC)IVHVD-_8W.I6:36]Q&'CD4Z;
M;95E/!%=C^SWJ5UX)\7>(/A;=7,MUIMA:Q:OX=DN'+R1V$CF.2V+'DB&50%)
MR=DJ#^&N'^&7B;2&^+7Q6B_M6R\R?4[(Q)]H3,F-/MP=HSS@@CCN*ZK1;B&Z
M_:J\,Q6LJ-<VWA35'O`K#(C>ZLA$#_P)7(^AKY[)ZU>GF48._+**NO2*=SW<
MVHT:F"=3K%NWS>Q]$444G\5?J!^="T4GX4?Q4`?%=M_RD!\<_P#8+D_])M(K
MZ"KY\M_^4@'CC_L&2?\`I-H]?0=?C7%'^_\`_;J_4_4^'_\`<EZO]`HHHKXX
M^E#FD_&EYHYI@%'-'-'-`!S11S1S0`<T<T<T<T`'-'-'-'-`!S111S0`<TFV
MEYHH`\R^(_@O5=-UR/QYX,A5_$UG$(K[3-VR/6[0<^0YZ"5>3')V/RGY6.-7
M1?$.D^./#L?B+1M]WI5\,7MF5*3QNAPV4^\D\97!7[WRC&2JUW'->1^-M%O_
M`(6>)+OQ[X9M);S2KHAO$N@VZY:=0,?;8%_Y[H!\RC_6*/[R@GU*-3ZPE3G\
M2V??R?Z/Y''4C[)N:^%[^7FCLT:626-DD2YOEAS%+D"/4K;K@XXW#/7H"<C"
MN14<0C:*UCBF:*`N?[/NG7YK67H;>0'MP5P>O*\,%)BCNM.U32;75=-O%N/#
MU\%NX+RU8$6SMR)D/]PY.X=!DY&TMB>4,[79FM@\P4+J-E&#B9,86>,=<X';
MD[=O)5:Q^!V8S@M?M;_X;^(;[QSX?LI'L9F!\5^&X1O9L#'V^V7O(JC+`#]Z
M@Z!UKUK1=:L?$.DV>J:9=QWNGWD2S07,+;DD1AD$&L2)I6FMS%.LUZL>^SNR
MWR7\'4QN1_$!SGZ,."ZCSE;@?`W6)=:L4D'PSU2Y+:E9;>?#]VS?-,JCI;LQ
M_>*.$8[Q\I-=3C];BH_;6WFNWKV[[&:E[%W^R]_+S]#K/CQ_R3U?^PUHW_IS
MM:_0:OSW^.DJ3_#B*2-UDC?6-&970Y#`ZG:X(/<5^A'UK[SA?_=)?XG^2/CL
M_P#]XCZ"K1^-'Y4?C7V)\N.INZC=1GWH`/QI?QI/QHYH`,^]'XT+1^-`"_C2
M9]Z2EW4`'XTN12?C1G%`!GWH_&DHH`?3<^]'XTE`"_>I*7\*/PH`/O4E+^%'
MX4`)1110`4^F44`%*M'X4?A0`E%%/H`;_%1NH_BH_AH`,\4E%+^%`"4O\5)1
M0`C=*^'/BI_R=-\3O^O+PS_Z'/7W&>E?#GQ4_P"3IOB=_P!>7AG_`-#GKY_/
M?]QG\OS/8RC_`'N'S_(B_P"8XW_87'_I$*X_XM?\DG\:_P#8"U[^35U[?\AQ
MO^PN/_2(5R'Q:_Y)/XU_[`6O?R:OR_"_QX>J_-'Z'4^"?HSO/!?_`")NA?\`
M7A;_`/HM:VN:Q?!?_(GZ#_UX6_\`Z+6MJO-J_'+U?YG7#X5Z(***3=4%"\TC
M4M%`!1S2;J6@!-U+110`FZEHHH`*0FC=2T`%`-%%`!GBBBB@`HHHH``:^:_V
M@KB.U_:8^!(E;9]HU%(HB1PS_P!H6#8SZX!-?2E?,W[:TA\._P#"L?&(&TZ)
MXBC8R#JJC;<?J;0#\:^BX>FH9A!OJVOO3/%SF#G@II>3_%'W92<[?>@$,`0<
M@\BEK]S/R$^;OA?\(/C/H_AJ?3-2\8^'_"*W>H7>IWMUH5@VH7]S-<3O*Y,M
MQMB3&\*`(FP%'->M_"[X4:9\*;#58;'4-4U:ZU:];4;^_P!6N!+-<7#*J,Y"
MA47(1>%4#BNVHI))%-W"D_BH/'>O%OV?_P!H*;XN:YXET[4=/CTUH9Y+[09$
M)QJ6D>?)!'<C)/S>9"^[&``\9Q\U.XK'M5>+?%3]E_PS\0O%Q\7P:3H+^)9(
ME@N?[?T>/4;2]11A!(C%71U'`DC=3C`8.``/::*&N;<J,K;'QAX!^!+ZQ\1/
MBOI+>`_A=Y=IJ%C%Y-QHS36]KFP@8>1&%4J#G<1N7YBW/>O>O@?^SYH'P3DU
M>^L;>P&M:OY8NYM.L$LK=43.R**)2Q5`68Y9G8D\L0%`K_"?_DM7QN_["VF_
M^FNVKUVLU".Y3G/8****T,@HHHH`^(]<LSX?_P""@^K7)EDQK&F+'Y;M\@5[
M.(J5'J3I\N3WP/2OHFO!OVF(_P#A'_VOOAGK"?NS>0VT3MV8++<VI'USJ4=>
M\U^0<5T^7&QGW2_!GZ=P[/FPKCV?YI`32?>I:*^)/J@YHYHI/QH`7FD^[2T4
M`'-)NI?QHH`.:.:*3\:`%YI&I:*`#FCFC\:*`#FCFBB@`YI/O4M%`'B^J0/\
M`=>N-4MXS)\,]6G+ZG9JN1HMPYYN4':W<G]XHX1CO'!85WTEM]C:T%O,HA/.
MFWN=R)NQ^X<CK&P`VGV`X94)Z6YM8;RVEM[B))[>5#')%(H974C!4@\$$<8K
MQK2U/P1UJ'PKJ[-<?#C5I?(T:^F8M_9,['BQE;KY3'_5.3\I^0G[IKUXR^MK
M^^O_`"9?YI?>CAE'V+_NO\'_`),[R0PFWEE=7MK(RYN8P?WFG7'7S`>RDD$G
MI\V[E6:I)HWE:[2XMH[FY\KR[^QV9COH"-OF(ISDXR,'W0Y^5J<\=U97RH3Y
MU^B%8W<@"_@&28V["1<D@].<C`9PL*K$D-J;>?R;7<?L%VZG_19,X-O(#@[2
M1MP<=-O#!#7+K?0TZ'AGCV.^^%>@Z?X8B$VJ^`M7UK26T&^&9&TMQJ%O(UG*
M3SY6U6,3G[N"A_AK]8L[N]?EE\2OB[IFM:+JNAZ!X>3QE:7\L6G:L)&_XE%C
M<3SI"K-<K]\[Y%)2(%LX;Y&W9_1/X*>"]?\`AS\+_#OAKQ/XGD\8ZYIML()]
M9DA\IIP"=H(+,3M7:NYB6;;N/)-?J.1.HZ#]I&SO>_?1;KH_SW/@<Y4?;1Y9
M75MNWSZG>444NZOISY\2BGTR@`HHI]`#****`%W4E%%`!2_=I**`"BBB@`HI
M=U)0`4444`%*#1^%)0`^F4^B@!O\5)3L\TM`#<XI*=^%)NH`2BG$T9%`"?Q4
ME.SS2;J`#=3J*;NH`/O4?Q4?A2Y%`#.W-?"7QQU"#PK^U7XK76V;1X?$5EH8
MTB[O8VBMKY[=IC-%',1L,B[E^3.XY&!7W=N]ZP/&'@O0OB!X?N]"\2:19ZYI
M-VNR>ROH%EB<=LAAU'4'J#R*X,9A8XRC*E)VOU.O"8AX6M&HE>Q\:-_R'&_[
M"X_](A7'_%K_`))/XU_[`6O?R:NM^/7P;O/V6_#Z^+O#/B/^UO!=G=1JG@_Q
M!</)>++)F-(=.N<,\C'?A8)0W3AU`KRGQ5\3-#\:_#'Q[86LTUEK=GX?UE[[
M1-1B-O>VA>,N`\;=1@_>7*GL37YM4RNM@L1"ZNKK5>JW70^^HYA2QE*3CH[/
M1^A[-X)_Y$W0?^O"#_T6M;7-8O@G_D3=!_Z\(/\`T6M;/WJ^7J?'+U?YGN0^
M%>B%YI/X:7FCFLBQ-M&VEYHYH`.:3&.:7FCF@!-M+S1S2-0`?=I>:.:1:`%Y
MHYHYI%H`7FDVTO-'-`!S1S1S2?Q4`&.U+S1S1S0`<UX5^VMH/]N?L_ZPP7+6
M=U:SX_V6F6)__')7KW3^*N%^.FB-XB^#/C?3T&Z:71[HQ+C/[Q8V9/\`QY17
M?E]3V6*I2[27YHX\9#VF'G'NG^1Z[\'?$G_"8?"7P5KI;>VHZ+9W;'_:>%&/
MZDUV->"_L-^(5\0_LQ^$&#9:R^U6!'7`BN940?\`?`3\Z]ZK^@X>]$_%9:,*
M**3^*K)/.?VAO%UWX,^#?B:]TSG6KF`:;IB@X+7ERZV\&/I)*I^@->!>(-#/
M[+OPM^'^M:[XCT=/$G@B[>*WL([T>;>Z-.X6>Q0R!&G9%VNGR#F!!C.2?I#X
MJ_"C2/B_HNGZ7K-UJ=G;V.H0ZE%)I-XUK+YL8;9^\7Y@`6S\I!!"D$8JOX)^
M!7@'X>71O-"\+6%MJ3'+ZG.AN;US_M7$I:1OQ:I:;9::2.WMKB.[MHIXFW12
MJ'1L8R",@XJ6BBJ(/(OA/_R6KXW?]A;3?_37;5Z[7D7PG_Y+5\;O^PMIO_IK
MMJ]<:DBF+12-7DG@_P"/">+OVA/&/PZALU%IH5A%-%J`S^_N`4^TQ@]"(Q/;
MCCD,6SVP[V%:YZY12-2T"/CW_@H#'_8^H?#+Q(OR/8WLR>9Z;);6]Y_X#8O^
M=>W\UYM_P4(T)M9^!MI(J_/;ZQ$BL/X3<03V@/YW*_I76>!=9'B+P1X>U8'=
M]OTZWNL^N^-6_K7YGQ?3UIS]5^1]_P`-3]V</1_H;GW:7FD6A:_-C[D6BBB@
M`HHHH`****`"BCFB@`HHHH`****`"BC'-%`!2%@`22`!R2:6N(^.'R_!7Q]_
MV`=0_P#2>2M:-/VE2,.[2^]I?J1.7)%R[)O\#=U#QMX=TEF%]K^F6949(N+R
M.,@?BWM7%>+_`(N?"77-#U#1]=\8^&KW3KJ,PW%JVI0OO4CIA6SGH01R#R.1
M6'H7PA\"VFDVDD/@WP^DIL-+D,G]F0;BS2MN;.W.3CD]Z[2#P[I6E7%Z++3+
M.S"ZM;JHM[=$P/+AX&!7IQCAJ52Z<KKT7^9Q<U:HK-*S]7_D>)>!?V@M,M9K
MWP#%<:G\1;JT7S?#^I:+"9+FYB#;0DSL`B21'`,K'8RD$\D@]_9_"CQ%\2-U
MW\1[^.STVXVO)X3T&9TM96`&#=S9#3'IE5VI\H!WX!J33UQ^T-HX''_%/ZQ_
MZ<[:O8:Z,7B%1<70CRN23;W=W?;HMKZ(RH4743525TG:W3IOU/,OC'I-EHGP
MNM=/TVS@T^RM]8T9(;:VC$<<:C4[7`50``*_0^OSZ^/'_)/5_P"PUH__`*<[
M6OT']*^UX8DYX63E_,_R1\EGR4<1%+L&ZDI?PI*^P/F1=U'W:/PI*`"EW4E/
MH`;NH6DHH`*7=3J*`&4NZC^&G4`,HI?O4E`!13Z90`NZDI=U'W:`#=2444`+
MNH_"DHH`7=1^%)10`4NZDI5H`-U'X4E%`"YYHW4?Q4E`"[J-U)10`4O\J2B@
M!/7BL'QAXPTCP'X7U/Q%X@OX=,T?38&N;J\N&PD2+U/N>P`Y)(`R36GJ%];Z
M;97%Y=3Q6UI;QM--/,X1(T499F8\```DD],5\(_$3XDW7[3'BJQU".*0?#73
M+GS/#FES`I_;MRA_Y"5PO:VCZQ*1SD.1EHUKS\9C*>#I.I4^2[OL=F%PM3%5
M%"'S?9%75_$VO?'CQ[:^,]>M9=,M+=6/A;P]=#_D$VS94W]RO3[5*,A5/W%^
M4=)#6)\0/A;X6^*&CQ6NJ:6;F+9)!ID\$AAO)6<'S)O/'S",AF)SE6!)*ME0
M>OD$(@N(Y'>XM!+B\F4?/?S]/)4=U!`4CIQLZ!L/E>6.6<RSI!>M'NO+I3E+
M"#J(T)ZL?7N<L>`JG\HQ&85\17=9RL^ENGDC]%HX2E0H^R2TZ^9YQ;_"S5]!
MM4M]-^*7B^*SL46"1V-G<*\H`"PPJ\!/!QGYCV7D[BL'B^'QY\-?"TNMZI\5
M99I"RQPV$GAVUN9;B=SB.WB6,QEW8X`QC)R>!T]*O-2TSPGH=QXDUV5-(T?3
M(6DB2?@6\>,%V'4R-G&.3SM');=RW@/PWJ?C[Q)!\0?%MI)9&-67P]H5P.=-
M@;@SRCI]ID'7_GFI"CG=3IUY2BZE:SBO[JNWV6GWOHBY4HJT*=^9^;T7=Z_<
M==\,O^$K;P5IK^-7LV\1R(9+J.QC*1Q9.5C^\<LHP"0<9SCCD]1ZTO-'->+4
ME[2;E:U^VWR/2C'EBHWO8.:.:.:.:R*#FCFCFCF@`YI/XJ7FCF@`YHYHYHYH
M`.:3^*EYI/NT`#4O-'-'-`"-2\T<T<T`'-(U&.U+S0`<U%<VZ7=M+!*H>.5"
MCJ>X(P14O-'-5%\LDR9>]&QXM_P3:OGL_AAXO\+SL6GT+Q!)!]$,,2G_`,B1
M2U]>5\:_L>S'PU^TW\=?"Y^5+BXBU..,\8S+)*Q'L1>1_E7V57]$X2I[2A"7
M=)_>D?BF*I^SK3CV;7XA11174<@44C4M`!1110!Y%\)_^2U?&[_L+:;_`.FN
MVKUS^*O(OA/_`,EH^-W_`&%M-_\`37;5Z]26Q3.=^(GC6S^'/@/Q#XIU#)L]
M'L9KV11U<(A;:/<D`#W-?,O@W2-3^&OCC]GK4+NT%S_PD,.KQZ]X@AE5HI=0
MU&-;WRN#E@98"%;IA0!7UQ/!'<P20S1I-#(I1XY%#*P/!!!ZBO`/%O[*GDZM
MH5UX!\0R>%=*L==L]:N/#4R>=IK/#,'9K=.ML[*74B,[&#8*CK2:8TT?0=%%
M%40>._M>6:W7[.WB^9DWC3X[?5,>@MKF*<G\HS7!?LUW1N/@;X0B9][6-H=.
M+>]O(T'_`+3KW+XN:!_PE7PJ\9:+MWG4-&O+0+ZEX'4?SKYC_8TUIM8^#\GS
M;A%JES(!_=%QLNP/RN:^&XLI\V$C/L_S5C[#AR=J\H=U^31[MS11S17Y&?I`
M4444`%%%%`!12;:6@`HHHH`****`"BBB@`HHHV^]`!7$?'#_`)(MX^_[`.H?
M^DTE=O7$?'#_`)(OX_\`^P!J'_I/)77@_P#>:?JOS1C6_AR]'^1#I?\`R!;/
M_L&Z3_Z-:M:X_P"/B^_["]O_`.BH*R=+_P"0+9_]@W2?_1K5K7'_`!\7W_87
MM_\`T5!5S^-_UU,H;(X;3_\`DX;1_P#L7]9_].=M7L%>/Z?_`,G#:/\`]B_K
M/_ISMZZR7X@7/B+Q%/X7\`:)<>._%4)V7%M8.$L]/)[W=T?W</?Y?F<XX0UZ
M%;"UL5*E"E%M\O3U?W'/'$4\/"<JLK*[_0H?'C_DGJ_]AK1__3G:U^@?S9XZ
M5\S_``]_9!:ZU2P\2?%?6U\7ZU:RI<VF@V*M!HFGRJ0R,L1.ZYD4C(DF)&>0
MBU],X]*_2,FP-3`8=TZC3;=].FBT/@\TQD,964Z:T2MJ.HHHKWSQ@HI?X:2@
M`HHI=U``U&?:C=24`%+NI**`"ES[4?Q4E`!12[J-U`!NI**7=0`;J2EW4E`"
M_>I*7/%&Z@!<BD^[1Q24`/HIE+G%`!Q1NI*7=0`N12TWUI*`'TW^*CH:2@!]
M,HHH`**.]?(7[37QLN_'>M:G\+O!VIR:?I5B!'XR\36C$-;HP_Y!MLPZW$@(
M#LO,:M@?.P`YL16AAZ;JU'9(VHT9UZBITU=LYKX\?%YOVA-:N_"6C32/\*]*
MNOL^JW=JWS>)[U&_X\H#GFU1A^\?.'92N=BN32\O[*MQ$9DMI%C7[==0_*EI
M$!E8(CV.#QCD`[N"R@P:3I,6AVMCI^FV4.G/#;B&RLD4>5IEJ.-S`<;CCIW(
MP#A6:IHFB$%M)'&T]J),V-LS?->3=3.Y],Y8'ZOR=N/R7,L?4S"MS;);+LO\
MS]'P6#A@Z?+'?J^X^,2));>3;I#=F/;8V;K\EE#C!ED`_BQV^BC'SL76,-K]
MD-]<3"/1;7-SY]RX`N&'S&YD8X&T8RO;C<.`F%L]/.J2SPR2>?`7_P!.N<8%
MS(./)7TC7H1]5))+UY_>2/\`M":_-IENS#X9:7<;+ZX0X&N7*-S;H>]M&P^=
MAP[#:/E#$^=2I^TNV[);OM_P7T1W2ERVLKM[+^NB'^'[6?X\>(K7Q/J<,D/@
M+39O.T'39E*G4YE/%_,I_P"68_Y8H>OWS_#7LG-,BC2&-(XT5(U`5548"@=`
M!3MU<^(K^T:25HK9=O\`@OJSHIT_9K5W;W?]=!>:.:.:.:YC4.:.:3=2\T`'
M-'-'-)G'%`"\T<T<T<T`'-)]ZEYHYH`.:3[U+S1S0`BTM'-'-`"=>M'\5#4O
M-`!S2?RI>:.:`#FCFD:EYH`^>O"<G_"(_P#!1%%^XGB;PVR^SL$S^8&G_K7V
MONKX<^.DG_")_M4?`?Q-]U)[YM,DD]-\L<*@_A=R_K7W)7[MD57VN`IOLK?<
M['Y%G%/V>,FN[O\`?J%%(M+7OGB"?=I:**`$_BI:**`/(OA/_P`EJ^-W_86T
MW_TUVU>NUY%\)_\`DM7QN_["VF_^FNVKUVDAL****8@HHHH`1E#J5894C!![
MU\+?L7J=&/C[PZ25_L[4(@(S_#Y8>R/ZV)K[JKX?^$D1\._M:?%S1O\`5K<2
M7$PCZ9Q<BZW?EJ8'X5\SQ'3]IE]3RL_N:/H<BGR8V'G=?@?1O-)]ZEYHK\0/
MU<*.:**`"CFBB@`HHHH`.:.:**`"BBB@`HHHH`*.:**`"N(^.'_)%_'_`/V`
M-0_])WKMZXCXX?\`)%_'_P#V+^H?^D\E=F$_WBGZK\T8UOX<O1_D0Z7_`,@6
MS_[!ND_^C6K6N/\`CXOO^PO;_P#HJ"LG2_\`D"V?_8-TG_T:U:UQ_P`?%]_V
M%[?_`-%054OC?]=3*&R.1\,?"+3_`(T?M*Z+H6K:IJNGZ5%X>UBZNH=(NC;/
M>H-3ME,#RK\ZQL7!;858[0-P!-?>W@GP+X?^'7AVUT+PMHUGH&C6HQ%9V,*Q
MQKZD@=6/4L<DGDDU\B?L[_\`)W%C_P!B?KO_`*=K.OMOW[5^M9+%+!4Y6U=_
MS9^<YK)_6IIO1?Y(=2[J2BO=/(%W4;J2EW4`)2[J-U&Z@`W4;J-U&Z@`W4;J
M-U&Z@`W4;J2B@!=U&ZCTHW4`&ZC=244`+NI*7=1NH`2BBB@`HI=U)0`^F4K4
M;J`$I5I**`'TRBEXH`2GTRB@!?XJ%I*7B@!>M)]ZDI>*`/*_VCF^(O\`PJ/6
MHOA;;PS^+)0L4;23+'+%"3B62WW_`"-.%SL#E5W$$GC!^,/ACJGAZWLSX=TB
MRO-.U319-C^&M91H=3CN6Y>ZO%<;B68LWF?,IR2"S,JC](>:\U^,/P!\&_&Z
MU@_X2+3635;,'[!KNG2FVU*P8]X;A/F4=RIRI[J:\7,LO684U'G<6MNWS1Z>
M7XUX.;ERW3W[_)GRRR0F"X\^1KBS63_3)E7YKZ?.T0J/[@.%V]\;<G#9GCAN
MK^_E0N4O74+=31MD6<1Y$,9_OL,$GK_$<?NQ5;QS\*_B9\!U6>[M7^(_@^RC
M\NUUS2;0#4=+CZ&2YL8QB;:AQYD'.%.8U#,3P>K?%*U\9PZ?X1^%NM6UYJ&I
MP_:+S7XG$J:5;,Q#3/ZW#MN5(SSNR6`"\_G%?*L5AY\DHV7\W2W>_P"FY]W0
MQ^'Q$.:#U[=;]BYXKU*Y^)FO7'P\\*S/8>']/VP^(M:M3M\E,#_0+=A_RV=?
MOL/]6I_O,,>IZ/H]CX=TFTTO3+2*QT^TB6&"V@7:D:*,``51\%^#M+\!>&[/
M1='@,-E;`\NVZ25R<O)(QY9V8EBQY))K;KRL14<K4J?PK\7W?F_P/1HQ2]^7
MQ/\`#R0G\-+S1S1S7`=(GW:7FCFD:@`VTO-'-'-`!S1S1S2?Q4`+S1S1S1S0
M`<T<T<T<T`'-'-'-'-`!S1S2+2T`'-'-'-'-`!S1S12?RH`7FCFCFB@#YE_;
MPBDTSX?^%?$]NI-QH6O17(('('ER,/\`R(D5?<]K=1WUK#<PL'AF19$8="I&
M0?R-?)W[7VBKKG[/?BI2!FT6"]#'^$13QNQ_[X#5[C^SCXA;Q3\`_A[J;DF:
M;0K-9B?^>JQ*DG_CRM7[!PI5Y\&X?RM_C9GYIQ%3Y<2I]TOPT/1J***^U/D@
MKR/X'_M`V?QEUGQ=IRZ>^F3:/?2+9&1\C4;#S9(8[R/@?*TD,RX&<;1SS6[\
M>O&MQ\/_`(/^*=:L5+ZI'9FWT^->KWDQ$-NH^LLB"O`+/P?KW[./PM^'OC77
M1:VE[X'D?2M1CAG5WNM`GD`9)"%56FA;RY0%R#Y3<DN:ENS+2NCZ^HJ.">.Z
M@CFAD66*10Z2(<AE(R"#Z5)5$'D/PG_Y+5\;O^PMIO\`Z:[:O7J\B^$__):O
MC=_V%M-_]-=M7KM)%,***SX?$&FW&N76C17]O)JUK!'<SV2R`RQQ2%@CLO4!
MBC@'_9-,DT****`"OBCQ5'_PC?[?TI_U8UC3E;T\SS;,#]#I?ZU]KU\:?M51
MG0?VK/A-K?W!=1PP%_79<M;X_P#*G7EYI3]K@ZD/)_D>EETO9XJ$O-?F>\<T
M<T4<U_/Q^S!1S110`4444`%%%%`!1110`<T444`%'-%%`!1110`?C7$?'#_D
MB_C_`/[%_4/_`$GDKMZXGXY?\D7\??\`8!U#_P!)Y*[,)_O%/U7YHQK?PY>C
M_(@TO_D"V?\`V#=)_P#1K5K7/_'U?_\`87M__14%9.E_\@6S_P"P;I/_`*-:
MM:X_X^+[_L+V_P#Z*@JI?&_ZZF4-D7_V=_\`D[BQ_P"Q/US_`-.UG7VUWKXE
M_9W_`.3N+'_L3]<_].UG7VWQFOUO)O\`<:?S_,_-\T_WJ?R_)"[J2G<4VO</
M*"EW4;J-U`"4444`+NI**5J``FC=24O%`#J*910`44NZDH`7=244O%`"44O%
M)0`444O%`!Q24OWJ.*`$HI]%`#***=M%`#:*?3>*`$HHI]`#?XJ2EXHXH`%I
M*7BDH`**7^&DH`;S7YT_'#X0>"?$G[4?Q-;4?"NE73F#P[,6:U0,))7E$KY`
M!W.%7<>IP,U^B]?#'Q:_Y.D^)O\`UZ>%_P#T;/7A9S.5/!3E!V>FWJ>OE,8R
MQ45)76IYM'^SUX#CU1([;2KK3U.I-#BQU6[ML)]F9\#RY1CYAFL#QO\`#4>&
M?!7B#5M)\6^,;"[T_2=7O8`OB&ZE026[?N\K([`CC!'>O9H_^0Q'_P!A=_\`
MTD:N)^*G_)+?&7_8O^(/YU^;87$UI5(P<FU=;^J/OZE&$8MJ*6CV]#TCPI<R
MWOA?1[B=S+/-9PR2.>K,4!)_.M3[U8W@O_D3]"_Z\(/_`$6M;.VO$J_&_5G?
M3^%"\TBTO-'-9EAS1S1S1S0`G\5+S1S2;:`%YHYHYHYH`.:.:.:.:`#FCFCF
MDW4`+S1S1S1S0`<T<TFZEYH`.:.:.:3=0`M'-'-'-`'-?$S03XH^&_BG1PN]
MM0TJZMAQGEXF4?J16-_P3W\1?\)!^R_H$9;>^GW=Y:DGJ`9VF0'_`(!*E=]S
M7B'_``3LF_L'3_BMX,+8_L/Q,Y6/^ZI!@'X'[(3^-?I7"%7^)2]'^A\-Q+3]
MV%3U7Y,^PJ**3[M?I9\`<'\8OA0GQ?T#2]+DU[4?#RV&JV^JK<Z7Y?FL\)+(
MO[Q648<JX.#@HM8^B_LR^`-/U"+4]5TJ;QCK,9R-3\67<FJ3`^JB8LD?_`%6
MO5:*6@[L:JA5`4``<`#H*=12-3$>1_"?_DM7QN_["VF_^FNVKUS^*O(OA/\`
M\EJ^-W_86TW_`--=M7KU);%,;(ZQ(SNP1%&68G``]:^0_@GJD]U^T9I_Q!O+
MEC#\4K'5Q86KO@I:6,ML+$A?]J`2R''_`#UKZE\9>&U\9>$-<T![RXT]-4L9
MK)KNT($T(D0H70D$!ANR/>OD;Q??77PM\=?!6Q\9:%#8^(/#>N6NBZ-XHTN)
MUT_4],GB>U>(KD^1,H>)VC?(^0E&()`F0XGVC_%2T459`5\?_P#!0V(Z79_#
MGQ(HV_V=J4R^9_=VK'>_^V%?8%?-?_!0#0?[<^`8;;G[/J]JI/\`=%QOM"?_
M`"9K&M%3IN+ZFU"3C54ET/0`>`1T/2EKF_AOK7_"2?#SPOJQ;>;[2K6ZW>N^
M%6_K71K7\[5HN%247TT^X_;J4E*FI+J+1116)H%%%%`!1110`4444`%%%%`!
M1110`4444`%<3\</^2+^/_\`L`ZA_P"DSUVU<1\</^2+^/\`_L`:A_Z3R5UX
M3_>*?JOS1C6_AR]'^1#I?_(%L_\`L&Z3_P"C6K6N?^/J_P#^PO;_`/HJ"LG2
M_P#D"V?_`&#=)_\`1K5K7'_'U?\`_87MO_14%7+XW_74RALB_P#L[_\`)W%C
M_P!B?KG_`*=K.OMKO7Q+^SM_R=Q8_P#8H:Y_Z=K.OML<,:_6\F_W&G\_S/S?
M-/\`>I_+\D%%%/KW#RAE%+Q24`%%.Z4M`#***?0`WBDI6I*`"BBG-0`GUI**
M*`"E^M.IE`!113Z`&K2444`%%+Q24`%/INVCB@!**7'-&V@!*7UHXH_BH`2B
ME^]1Q0`E*M&VDH`7[U)2\48Q0`+244NV@!IZ5\,_%O\`Y.C^)?\`UZ>&/_1L
M]?<S=*^&/BU_R=)\3?\`KT\,?^C)Z^?SS_<9_+\SV,G_`-[A\_R&Q_\`(8C_
M`.PN_P#Z2-7$_%;_`))5XR_[%[Q!_.NVC_Y#$?\`V%W_`/21JXCXJ?\`)+/&
M7_8O>(?YU^7X3^/#U7YH_0JWP2]'^1Z)X+_Y$_0?^O"W_P#1:UM5B^"_^1,T
M'_KP@_\`1:UM<UYU7XY>K_,[(?"O1!2;J7FCFLR@YHHYHYH`*3=2\TFZ@!:3
M=2\T<T`'-(M+S1S0`4<T<T<T`(M+1S1S0`FZA:7FCF@`HYI/NTO-`!S1S1S2
M?C0`;J\#_9ED_P"$5_;4^,OAX_)'JME#JD8Z!]IB<G_OJ\?\J]]YKYX:;_A$
M?^"A7@J[QY<'B/09+)VZ`NL=PQ'_`)!@'Y5]IPK5Y,=R?S1?X69\QQ!3Y\)S
M=FO\C[:I&I:*_83\N$:EHHH`****`/(OA+_R6GXW?]A;3?\`TUVU>NUY%\)_
M^2U?&[_L+:;_`.FNVKUVDAO<*K7^FVFJP+#>VL%Y"KK(([B,.H=6#*V#W!`(
M/8@&K-%,04G\-+10`BUY)^UI8F\_9S\=2+'YK6-B-25>N3;2)<?^TJ]<KG?B
M)H(\5?#[Q/HI7>-2TNZL]OKYD3)_[-2>PX[GS[^S+<^=\#?"L(?S!8Q2Z<&S
MVMYY(/\`VG7J/->`?L3:TVK?!V=7;+PZG+(RG^$W$45T1^=P:]_YK^?\TI^S
MQM2/9O\`.Y^TX&7M,-3EY+\K!1117EG<%(M+10`4444`'-%%%`!1S110`444
M4`'-%%%`!7$_'#_DB_CW_L`:A_Z3/7;5Q'QP_P"2+^/_`/L`ZA_Z3R5U83^/
M3_Q+\T8U?X<O1_D0Z7_R!;/_`+!ND_\`HUJUKC_CXOO^PO;_`/HJ"LG2_P#D
M"V?_`&#=)_\`1K5K7/\`Q]7_`/V%[?\`]%05I/\`B/\`KJ90V1>_9W_Y.XL?
M^Q0UW_T[6=?;G&XU\2?L[_\`)W%C_P!B?KG_`*=K.OML+\QK];R;_<:?S_,_
M.,T_WJ?R_0*7UHQS1MKW#R0XHXHVT;:`$HHI=M`"4O%&VC;0`E+Q24NV@`XH
M_BI*7;0`-1Q0`*-M`"44N,T;:`#BDI=M)0`OXTE%+MH`-M)12[:`$I>*=3=M
M`"44O\5&V@!**7;1MH`2BEVT;:`#^*DI5H6@!U-:C;1MH`=3=M&VC;0`-]RO
MA?XM_P#)T?Q,_P"O3PO_`.C9Z^YFZ5\,_%O_`).C^)?_`%Z>&/\`T;/7S^>?
M[C/Y?F>SE/\`O<?G^0R/_D,1_P#87?\`])&KB/BI_P`DL\9?]B]XA_G7;Q_\
MAB/_`+"[_P#I(U<1\5/^26>,O^Q>\0_SK\PPG\>'JOS1^@U/X<O1_D>B>"O^
M1-T+_KPM_P#T6M;7-8O@O_D3=!_Z\+?_`-%K6US7F5?CEZO\SLA\*]$(M"TM
M%04'-'-'-%`"+2\T<T<T`'-)_%2\T<T`'-'-'-'-`!S2?Q4O-'-`!S1S110`
M<T<T<T4`)_#2\T<T<T`'-)_#2\UY_P"+_C%INAZN^@:'9W/B_P`6``_V+I.&
M,`/1KF4_);K[N<^BFMJ-&=9V@K_UU[?,B=2--7DSO99DMXGEE=8XD4LSN0%4
M`<DD]!7R!\;OBIHFJ_'OX,^)?#S7&H:?H^O)87>LPPD6+^9/!NCBF/$C*BS$
M[,@`]>M>U0_"G6OB#,E[\3-3CO[7<'C\*Z4S)IL7<>>QP]TPX^_A,]$K@?V[
M-!2W^`UE=Z;"EH="U2VGMU@0(L65>%0`.`-TJ_E7TN3RI87&T]>:3=M-E?3Y
M_A\SP\SC4KX6>EE:^N[M^1]TTBUG^'-9B\1>'M+U6#!AOK6*Z3']UT##]#6C
M7[4?DP4444`)ZTM%%`'D/PG_`.2U?&[_`+"VF_\`IKMJ]>KR+X3_`/):OC=_
MV%M-_P#37;5Z[20V%)_%2T4Q"?Q4M%%`!1110!\+?L=Q'0=<^)?AIOD?3=4"
M^7_=\N6XLQ_X[9+7TM7R98:IXD^'O[7WQ/M="T./7DGDGN;O3UN1!</#N@NM
M\!;Y&<-J+':Q7(S\P/7Z)\#?$[P_\0H[A=*NV34+4[;S2KV,P7MFW]V6%L,O
MUQ@]B:_%^(<)..,G42T=GZ:=>Q^KY+B(RPL8-ZJZ_P"&.JHHHKY(^A"BBB@`
MHHHH`****`"BBB@`_"BBB@`H_"BB@`KB/CA_R1?Q_P#]@#4/_2>2NWKB/CA_
MR17Q[_V+^H?^DSUU83^/3_Q+\T8U?X<O1_D0Z7_R!;/_`+!ND_\`HUJUKC_C
MZO\`_L+VW_HJ"LG2_P#D"V?_`&#=)_\`1K5K7'_'Q??]A>W_`/14%:3_`(C_
M`*ZF4-D7_P!G;_D[BQ_[%#7/_3M9U]M=S7Q)^SO_`,G<6/\`V*&N_P#IVLZ^
MV^YK];R;_<:7S_,_.,U_WJ?R_0DIO%&VDKW#R1?XJ7BDVTE`"_Q4ZF44`%%+
MMI*`'T4RB@!6I6IM%`!1110`^F44NV@`^]2\&FT4`%+MI**`"EVTE+MH`=3=
MM)3Z`&4[:*;10`NVC;3J90`NVC;24OO0`;:-M'\5&.*`#&:-M.IE`"[:=3?X
M:2@!67BOA?XM_P#)T?Q,_P"O3PO_`.C9Z^Z&7BOA;XM?\G2?$W_KT\,?^C)Z
M^?SS_<9_+\SV<I_WN/S_`"&Q_P#(8C_["[_^DC5Q/Q6_Y)5XR_[%[Q!_.NVC
M_P"0Q'_V%W_])&KB/BI_R2SQE_V+WB'^=?F&$_CP]5^:/T&I_#EZ/\CT3P3_
M`,B;H/\`UX0?^BUK:YK%\%?\B;H7_7A!_P"BUK:YKS*OQR]7^9V0^%>B#FCF
MCFD6H*#[M+S1S1S0`<T<TBTO-`!S1S1S2?Q4`+S1S1S1S0`<T<T<TGWJ`%YH
MYI.HI>:`#FCFCFL_7O$&F^&-+GU+5[^VTS3X5W2W5U*(XT'N3_DU48NH[1W$
MVHJ[-#FN7\<?$C0/AY;0/K%[MNKAMEIIUM&T]W>/_=AA0%W/T&!W(%<8WCCQ
MA\5%\KP/9'PSX??@^*M:MCYLR^MI:-@MGM)+M7T5JZCP/\)]"\"W$^HPI<:M
MK]T,7>O:K)]HO;CV,A^ZOHB!5'85W>QIT=:[U_E6_P`WLOS\CF]I*I_#6G=[
M?)=3E_[)\>?%;YM7FF^'?A5^FF6,JMK%VG_3:=<K;@_W8]S]1O%>@>$?!6A>
M`]'32]`TNWTNQ4[C'`O,C'J[L>78]V8DGN:V^:.:RJ8F4UR+2/9;?/JWYLTA
M2C%W>LN[_K0.:\K_`&HM%_M[]G[QS!L\SR-/:^V^OD,L_P#[3KTZ[O(-/M);
MFZFCMK:%2\DTSA$11R26/`'O7CWB3X@:G\8='U3P_P##W2(]4TJ]@EL[KQ/J
MH:+3%5U*L(`/GN6P2,IA,]7[5O@*<_;QJ1VBTVWHE9I[F.*E!TY0>[35NNW8
M]?\`V2M?/B3]FOX=79D\UHM(BLF?U:#,!_6,UZW7RO\`\$V]>?5?V:X=/E)$
MVCZM=V;H3RI<K<$?G.:^I_X:_?Z;O!,_%ZD;3:%HHHK0S"BD6EH`\B^$_P#R
M6KXW?]A;3?\`TUVU>NUY%\)_^2U?&[_L+:;_`.FNVKUVDBGN%%%%,D**3^*E
MH`****`/BKQ]#_PC?[?UC(?D36M+C(/]XR6LP/\`Z;4KU+QS\*]"\>26]W>1
M36&M6H_T/6M-E-O?6O\`N2KR5]4;*GN#7G/[74)T']IGX.:\!M2X9+8R>ZW<
M<`!_X#J+U[M7Y-Q0YT,;"K!V;7Y.WZGZ3P^XU<+*G)72?^1Y+_PF'C/X5?N_
M&%D_BWPXG3Q-HMM_I5NOK=VBY)`[R0Y'&2BUZ/X;\3:5XPT>WU71-1MM5TZ<
M9CN;202(WJ,CH1W!Y%:=>;^(?@S;?VQ/K_@[49?!?B68[YKBRC#VE\?^GJV.
M$D_WQM<9X:OE.:CB/C]V7=;/U73U7W'TG+4I?#[R[/?Y/K\STBBO*['XR7?A
M.\ATKXEZ9'X7NI'$4&N6[F71[QCTQ,1F!C_<EQ[,U>I)(LJ*Z,'1@"K*<@CU
M%<U2C.C;F6CV>Z?HS:%2-3Y=.J]4.HHHKG-0HHHH`****`"BBB@`HHHH`*XC
MXX?\D7\?_P#8OZA_Z3R5V]<1\</^2*^/O^P#J'_I-)79@_\`>:?JOS1C5_AR
M]'^1#I?_`"!;/_L&Z3_Z-:M:Y_X^K_\`["]O_P"BH*R=+_Y`MG_V#=)_]&M6
MM<?\?5__`-A>V_\`14%5+XW_`%U,H;(O_L[\_M<V/_8H:Y_Z=K.OMO&":^)/
MV=O^3N+'_L4-<_\`3M9U]N>M?K>3?[C3^?YGYQFG^]S^7Y(-M&VDI>*]P\D-
MM&VCBDH`7;1MIU%`#=M'%'%.H`;MHVT<4Z@!NVC;3J*`&[:7:*6B@!O%'%.I
ME`"[:-M'WJ7:*`$VT;:`*2@!>:-M+M%)MH`&HVTNT4M`#=M'-&VC;0`$4E%%
M`"[:-M)10`H%&VDI>:`#;1MIU,H`7;1CFC'%.H`97PQ\6_\`DZ/XE_\`7IX8
M_P#1L]?<]?"_Q:_Y.D^)O_7IX8_]&3U\_GG^XS^7YGL93_O<?G^0V/\`Y#$?
M_87?_P!)&KB?BM_R2KQE_P!B]X@_G7;1_P#(8C_["[_^DC5Q'Q4_Y)9XR_[%
M[Q#_`#K\PPG\>'JOS1^A5/X<O1_D>B>"?^1.T'_KP@_]%K6US6+X+_Y$_0?^
MO"W_`/1:UM<UYE7XY>K_`#.R'PKT0<TC4O-'-04'-'-'-'-`!S1S1S1S0`<T
M<T<T<T`'-'-'-'-`!S1S1S1S0`<TUF"J68@*!DDG@5PWC/XO:/X6U0:)8P7'
MB7Q5(NZ+0M)427`!Z-*20D"=/GD*CTSTK`7X9>(_B8PN?B1J*0Z2QW)X1T69
MEM,=A=3\/<'IE1MCX^ZW6NZ.&T4ZSY8_B_1?KHO,YY5M>6FN9_@O5EC4OC)-
MXDOI]'^&^EIXMU")S%/JTDABTBR;OYEP`?-8?\\X@Q]2M3Z#\&8KC5H->\;Z
MF_C3Q!"WF0&ZC$=A8-_T[6N2JD?WVW/Q][M7H.F:99Z/806-A:PV-E;H(XK>
MWC$<<:CH%48`'TJUS3>)4%RT%RKO]I_/IZ*PE1YGS5'=]NB^743BEYHYKDO'
M/Q1T#X?FWM]1GENM6NN+/1].B-Q?79](X5Y(]6.%'<BN6G3G6ERP5V;RG&"O
M)V1UFVO.O$_QEL[76)_#_A/3IO&?BF([9;'3G"V]F?6ZN#\D(_V>7/9367_P
MBOC;XK_/XINY/!7AI^GA_1[G-_<KZ75VOW`>\</K@R&O1/#/A71O!FCP:3H.
MFVVDZ=#]RWM8PB@]R<=2>Y/)[UV<M'#?&^:79;?-]?1?><W-4J_![J[O?Y+H
M>?VOP?OO&EQ#J/Q-U*/Q%(C"2'P]9*T>D6S#IF,_-<L/[TN1Z(M>IPQ);Q)%
M$BQQH`JH@P%`X``["G\T<UA4Q$ZLES/1;+9+T1I&C&/J^O5_,\+_`&"9O[`\
M>?'3P<3L73O$`O(8_5)'G0$#_<AB_,5]CU\7_LS1^1^VW\9O*=UCELHM\0/R
MY5+4AL>N9'_.OM"OWW`2<\-3F^L5^2/QO&Q5/$SBNC?YA1117<<04444`>1?
M"?\`Y+5\;O\`L+:;_P"FNVKUVO(OA/\`\EJ^-W_86TW_`--=M7KG\5)%,6BB
MBF2%)^%+10`4444`?('_``49A;3/"O@7Q*JDG3-5F!*]1B!KM<?\#LDKT'P'
M\3?#GQ&M9I-%OM]U;D+=Z=<H8;NT;^[+"V&0^Y&#V)JC^WMH/]N?L]W3[<K:
MZI9%_9)I1:N?^^;AJYO0?A_H7Q<^&O@GQ'<"?3?$+Z-:3VVO:7+Y%];EH5)`
MD'WER3E'W*><BOSSBJE2E[.=2ZW5UTV>JZ_(^XX=J5%SQA9[.W_!/7:*\D_X
M37QA\*OW?C:Q;Q/X>3IXJT.V/G0KZW=HN2`.\D6Y?55KTK0?$&E^*=)M]3T>
M_MM2T^X7=%=6LHDC<>Q'\NU?FU3#3IKFWCW6J_X#\GJ?=0JQF[;/L]RS?6%K
MJEG-9WMO%>6DRF.6"=`Z2*>H93P0?0UY=)\+=>^'+-=?#74HX]/!WR>$M8D9
M[!NY%M)R]J>O`W1Y_@'6O6:*5+$3HW2U3W3U3^7Z[CG2C4U>ZZK<X+P;\8-+
M\2:H-!U6UN?"WBU5W/H>K`)+(!U>!P=DZ=?FC)]P.E=[6%XR\"Z#\0-).F^(
M-+@U.U#;T\T$/$XZ/&XPR,.S*01ZUP/V+Q]\)OFL9+CXC^%DZVES(JZS:)_T
MSD.$N@/[K[7_`-IC73[*CB/X3Y9=F]/D_P!']YCSU*7QJZ[K?YH];HKF_!'Q
M$T#XA6,L^B:@)Y;=MEU9S(8;JU?NDT+`/&WL1],BNDKBG3E3DXS5FCIC*,US
M1=T%%%%9E!1110`4444`%<1\</\`DB_CS_L`ZA_Z325V]<1\</\`DB_C_P#[
M%_4/_2>2NS"?[Q3]5^:,:W\.7H_R(=+_`.0+9_\`8-TG_P!&M6M<?\?%]_V%
M[?\`]%05DZ7_`,@6S_[!ND_^C6K6N/\`CZO_`/L+VW_HJ"JE\;_KJ90V1?\`
MV=O^3N+'_L3]=_\`3M9U]M=S7Q+^SI_R=S8_]B?KG_IVLZ^V]O6OUK)?]QA\
M_P`V?F^:?[W/Y?DA=M)2[:-M>Z>4'-&,T;:-M`!S24[:*3;0`E%+MHQB@!*7
M;1MHVT`'-)2XQ2[10`FVC^&C;1MH`2BBEVT`"TE+MHVT`&VC;24NV@!*5:-M
M)0`44JTO-`#:***`%6DI],H`**7;24`+_%0M)2K0`E%+MI*`%_AI*7;1U-`"
M5\+_`!:_Y.C^)O\`UZ^%_P#T9/7W17PQ\6O^3I/B;_UZ>&/_`$;/7S^>?[C/
MY?F>QE/^]Q^?Y#$_Y#$7_87?_P!)&KB/BI_R2SQE_P!B]XA_G7;Q_P#(8C_[
M"[_^DC5Q'Q4_Y)9XR_[%[Q#_`#K\PPG\>'JOS1^A5/X<O1_D>B>"?^1-T'_K
MP@_]%K6US6+X)_Y$W0?^O"#_`-%K6US7F5?CEZO\SLA\*]$'-'-)MI>:@H3[
MU+S1S2;:`!:7FCFCF@`YI/XJ-M+S0`<T<U3U;5['0-.N-0U.\@T^PMTWS7-U
M*(XXU[EF)``KS`_$?Q1\4,P?#S3ET[16X;Q=KD#"%AZVEL</.?1VVI_O5TT\
M/.HN9:);MZ+^O)79C*K&.CU?9;G<^-?B#H'P^T^.\UW44LQ,WEV]NH,EQ<R=
MDBB4%Y&/HH-<1Y?CWXL\R_:?AMX5D_Y9H5;6KM/=N4M`?0;Y/=#71>"OA'HO
MA#4I-:G>XU[Q/.NV;7M6<371'=4X"Q)_L1A5]C7;\UT>VI8?^"KON_T7ZN_H
MC+DG5_B.R[+]7_D<]X,\!:#\/M+:PT'3(M/A=O,FD7+2SOW>61B6D8_WF)-=
M#S1S4<TT=M"\LTBQ11J6>1VPJ@=22>@KBE*=67-)W;-XQ5-6BK(?]ZLGQ1XL
MT;P5HTVK:[J=MI6G0_?N+J0(N>RC^\Q[`9)["O/[KXO:CXVN)=/^&6F1^("C
M&.;Q'?%H](MB.#M<?-<L/[L7'JXK2\+_``9L[/5X?$'BG4)O&?BF/F/4-20"
M&T/I:VX^2$>XRY[L:[/J\:2OB';R7Q?\#Y_<9>V<]*2OY]/^"9'_``DWC?XK
M?)X8M9?`_AE^NO:M;YU"Y3UMK5N(P>TDW/.1&:Z_P+\+M`^'PN)M-MY+C5;O
MF\UC4)3<7UV?629OF/\`NC"CL!76\T<U%3$MQY*:Y8]EU]7N_P`O(J-%)\TW
M>7=_HMD'-'-'-)MKB-P_AI>:.:.:`/!OV:_^3VOC%_UXI_Z+LJ]W^+W[4'PU
M^!=S!9^+O$D5GJ<P#QZ=;1/<7)4]&,<8)4'!P6P#CC-?*GA/XCP_"/\`:$_:
M*\8SHLPTC1//CA8X#R^78K$A/^TY5?QJI\%K'1_@O\*9?VC/B3:#Q;\1?&%Z
MHT2&^D2,[Y6(AVO)\D6\*7,G2.(*!C!#?T#E[MA*27\L?R1^-8Y7Q,V_YG^9
M]Q_#OXF>&/BMX<CUWPGK$&LZ:S&-I(<JT3@`E)$8!D<9&58`\CCFK_BWQAHG
M@/0+O7/$.J6NC:1:KNFN[R0)&G8#)ZDG@`<D\"OD[]CCXT:M\9OC[\3=0O?#
M$'A:XM]/M;/6;6RN1/!)?0SS(DFX<%S&60D$@B(')&,<_P#%#39_VPOVPI/A
MO=W$R?#GP%&MUJD$3E5N;C"[@2#]XEQ$#U54F(P3FO1YM+HX.76S/H?X7_M=
M_"GXP^(FT/PSXH2XU1F806]W;2VIN<#)\KS%7>0.=HYQSC%>QU^;WQP_:RT_
M5H=(\$>`_`-A%X1AUN*S\-:U8W423)J%I<1$20VZ#,:$L%&[!=9"<\E:_2&B
M+N*2L>1?"?\`Y+5\;O\`L+:;_P"FNVKUVO(OA/\`\EJ^-W_86TW_`--=M7KM
M4B6%%%%,04444`?(O[3GQ.\#WGQ<?P-\3O&M]X2\#VVDVT[6.GRS0R:K=W,L
MH'FO"I;R8D@R1PNZ5=QX`KSB:\U_]@SQIX<UK2_$][XT^`7B:5(R+J<7!L"X
MW!XW''W?G4K@2*K@@,%8]#_P41^!/B/5+S0OB[X+LH]2U?P_;-9ZA9M9QW9-
MOERDXB=65_+,DF05)`*L/N$CS?3[RTA_X)FW7ASQ%K>F:CKMW=+_`&#I=E?1
M7=V"UVCPQ*L;,=^?,)4<JK8(&"!@[W9T*UD?9W[45K_;O[-OCV:S99_)T:34
MX&0[@Q@`N$(QUYC!%>8_LO7B7GP-\.1(<I8FYT]1Z+!<RQ*/^^4%>M>`?!6I
M']FO0/".O(5U5O"D&EWL<AR5E-H(W5CW(.03[5\V_L'Z\^N?!6ZW+(IM]6E0
M^8N"7>&&5SCT+RN??.:^/XKI\V#4^S7XJQ]/PY/EQ,H=T_PL?1M>::]\&88=
M7GU[P3J;^"_$,S;YVM8Q)8WS?]/-KD*Y/]]=KC/WJ]+HK\HIUYT7>#_R?JMF
M?HLZ<:BM)?UY,\LTWXS3^&;Z#2/B1IB>%+^5A%!K$4AETB];MLG('E,?^><H
M4^A:O4E974,I#*1D$'@BJ^I:;::Q8SV5_:PWME.ACFM[B,21R*>H93P1[&O+
MF^&/B+X:,;GX;:DDFE*=S^$=:E9K,CJ1:S<O;'KA?FCR?NKUKIM1Q.WN2_\`
M)7\]U\]/0QO4H[^\OQ_X)ZU17">#/B]I7BC4SHE_;W/AKQ5&NZ30]641SL!U
M>%@2DZ=?GC)'KCI7=URU*,Z+Y9JS_K[_`)&\)QJ*\7<XKQO\)=$\:WL6JYN-
M%\1VZ[;;7=)D\B\B']TMC$B?[$@93Z5S(^('BOX5_N?'UC_;F@IPOBS0[=B(
MU];NU&6B]WCW)ZA*];HZ\5O#$OE4*JYH_BO1[KTU7D92HZ\\'RO\'ZHHZ+KF
MG>(]+M]1TJ^M]2L+A=\-U:RB2.0>H8'!J]7F6M?!E=,U2XUWP#J1\&ZW,WF7
M$$47F:9?-_T\6V0,G_GI&5?GJ>E-TGXS-H=_;Z-\0]-_X0_5IG\JWOS)YNEW
MK=O)N<`*Q_YYRA6]-W6KEAHU%S4'S>7VE\NOJOP$JSAI55O/I]_0]/HI`00"
M#D'H:6O/.D*.***`"N'^.'_)%?'W_8!U#_TFDKN*X?XX?\D5\??]@'4/_2:2
MNS!_[S3]5^:,:O\`#EZ/\B+2_P#D"V?_`&#=)_\`1K5K7'_'U?\`_87MO_14
M%9.E_P#(%L_^P;I/_HUJUKC_`(^+[_L+V_\`Z*@JI_&_ZZF4-D7OV=_^3N+'
M_L3]<_\`3M9U]MU^8VJ:/J&J?'[P_)HWB35?"FKVFB:Q<6NIZ3*%='&HP`"1
M&!26,[CNC<%3QW`(^A_"'[76L_#\Q:;\9=*C@L`0B>.-!@=]/8=`;RW^:2U/
M3+#?%D_>0<5^FY1C*,*%.A*5I6V?75[,^$S3!UI5IUHQO&_3I9+<^LZ7;6=H
MNM:?XDTJVU/2;^VU/3;J,2V]Y9RK+#,AZ,CJ2&!]0:T*^J/G0HHHH`***7F@
M!*7[U)10`NVA:/X:2@`HHHH`7=2444`%%+S24`%%+^%)0`4444`%%+_#24`%
M%%+ZT`)1110`4444`.YI:92\T`*M+3*5:`'4WFA:&H`7FEIE+_%0`<U\+?%O
MG]J3XF_]>GAC_P!&SU]SL0O).!W)K\__`!AXRT/QM^TO\5;O0-7L]:M+9?#=
MI+<6,RS1K,DLV]-RY!*DX(!X/'6OG\\_W&?R_,]C*?\`>X_/\C7C_P"0Q'_V
M%W_])&KB?BM_R2KQE_V+WB#^==M'_P`AB/\`["[_`/I(U<3\5/\`DEGC+_L7
MO$/\Z_,,)_'AZK\T?H53^'+T?Y'H?@G_`)$W0?\`KP@_]%K6RM8W@O\`Y$W0
M?^O"W_\`1:UM<UYE7XY>K_,[(?"O1">E+S1S1S4%!S1S2-2\T`'-'-(M<5XW
M^+6A^#+V+2L7&L^([A=UMH6DQ^?>2C^\5SB-/]N0JH]:UIT9UI<L%=D3G&FN
M:3LCM3PM>9ZU\9EU+5+C0O`.F'QGK<+>7<3Q2^7IE@W_`$\7."-P_P"><89^
M.@ZU1_X0#Q7\4L3>/[[^P]#?E?">AW+`2+Z7ET,-+[I'M3U+UZ9HNB:=X<TN
MWT[2K&WT[3[==D-K:Q"..,>@4#`KKY:.'^+WY=E\*]7U^7WF%ZE7X?=7X_=T
M//M)^#+:YJ%OK/Q#U)?&&K0MYMO8F/R]+L6[>3;9(9A_STE+-Z;>E>G@8&.!
MZ"EYI/O5S5*TZS7,]MET7HMC:%.-/X5_F_5B\T<URWCGXEZ!\/+>W.K7A%Y=
M'99Z;:1F>\O'_NPPKEG/T&!W(KC?['\=_%GYM:GG^'OA=^FEZ?,&U>[3_IM<
M+E;<'^Y%ENH+BMJ>&<H\]1\L>[Z^BW?Y$3K)/EBKR[+]7T-KQ=\8M/T76'T#
M0;*X\8>+`.='TL@_9\]&N9C\ENONYSZ*:QX?A+K'C^9+WXF:G%J5L&#Q>%M+
M+)ID1[><3A[IAQ]_">B5WOA'P7H?@/1X]+T#2[?2K%#N\NW7!=CU9V/+L>[,
M23W-;G-7]8C1]W#JWF]_EV^6OF0J3J:U'?RZ?\$AM+2"QMHK>VACM[>)0D<,
M2A411P``.`!Z5-S2'GI0U<'Q'4+S1S2-2\T@#FCFCFCF@`YHYI/X:/:@#Y&T
MOX7'XT?';]HOP4ETEG-JFDHD-Q("425!821EL<[=Z+G'.,UK_%KX.^//C5\!
M/!'PGNOAYK>D>*_"HMX$UD7-H=$D$,)@\PR^;YA5DPVT1[P>,'OU7[-?_)[7
MQB_Z\D_]%V5?9E?T%E\4\'2_PQ_)'XUCI-8FIZO\SQK]EC]G#3/V9_ANN@VU
MPNHZQ>2_:M4U()M\^;&`JCJ$4<*#[G@L:\[T_P"'_B?X`_'SXE^+;/PEJ7CC
MP?X\6&9QH#PM?6%R@;<CQRR1AD8R2$,K'&%!%?5'W:6O1Y5T/.YF?!?[)W_!
M/V3P+\31X]\6PS6EGITYFT'0;UXI;I&_@ENFB+1ADSE50GY@"2,8/VWXO\8:
M-X"\.WFN^(-0ATO2;0*9KF8G`RP50``2S%B%"@$DD``DT_Q1XLT;P1H=SK.O
MZI::/I=L-TMW>RB.-?09/<]@.2>E>=PZ'XR_:@;2H-'T&3PE\.(=4L=3E\1>
M(H7BO-36VN8[E%L[/Y75':)1YTQ7Y6)5&ZU+M312O49A_L\>)#XM^)?QEU;^
MR=3T:.YU;3FCM=8M3;7.S^S8`KM$WS(&`#@-@[6&0#P/=6IGQ4_9L?Q#XLOO
M&_@3Q+<^"O'5VL?VN1U-UIFJB-`D:W=JS`$A5"B2(HX'=L8KS2/XO7_@76+;
MP[\6=#_X0369W$-IJHE,VB:D_;R+O`",>OE3!']-W6IA-/1E3@UJCT^BD!!`
M(Y!Z8I:V,0HI/XJ/>@!:YJS^&GA#3_$;>(+7PIHEMKS$EM4ATZ%+HD]<RA=W
M//>NEHH`:_W6^E?"?_!/_P#Y(_K/_8;;_P!([6ONMONGZ5\*_P#!/_\`Y)#K
M/_8:;_TCM:^0XH_Y%[]4?4</?[W\F?35%%%?C)^H!1110!@>-/`.@?$+2QI^
MOZ9#J$"-YD3ME98'[/%(I#1L/[RD&N%\GQ]\)^8&N?B1X53K%(RKK-FG^RQP
MEV`.QVR>[FO6:*ZZ>)E!<DES1[/].J?H83I1D^9:2[K]>YSO@GXAZ!\0K&2Z
MT/44N_);R[BV=3'<6LG=)8F`>-AZ,!715Q'C7X1Z)XOU"/6(GN-!\30+MM]=
MTEQ#=*.RN<%94_V)`R^PKFU^(OBCX7_N/B%8#4]&3A?%VAV[&)5];NV&7A/J
MZ;T_W:U^KPK:T'K_`"O?Y/9_GY$>UE3TJK3NMOGU1ZW5/5M'L=>TVXT_4[.W
MU"PN%*36MU&)(Y%]&4@@BC2=8L/$&FV^HZ9>V^H6%PH>&YM9!)'(OJK#(-7*
MXO?I3[-&^DEW1Y)_PKGQ/\+_`-_\.]0&HZ,O+>#]<N&,*KZ6ER<O`?1'W)S_
M``UT?@KXN:+XOU*31IUN-`\3P+NGT'5D$-T!W9.2LJ?[<99?<5W%<[XU^'OA
M_P"(6GQVNNZ<EX(6\RWN%)CN+9^SQ2J0\;#U4BNU5X5M,0M?YEO\^C_/S,/9
MRIZTGIV>WRZHZ*BO)/,\??"7B5;GXE>%4_Y:(%76K-/<<)=@#N-LGL]=UX+\
M>^'_`(@Z6U_X?U*+4(4;RYHQE)8'[I+&P#1L/[K`&L:F&E!<\7S1[K]>J?J7
M"JI/E>DNS_3N=#7$?'#_`)(OX_\`^P#J'_I/)7;UQ'QP'_%E_'W_`&`=0_\`
M2:2GA/\`>*?JOS0ZW\.7H_R(=+_Y`MG_`-@W2?\`T:U:UQ_Q]7__`&%[;_T5
M!63I?_(%L_\`L&Z3_P"C6K6N/^/K4/\`L+VW_HJ"KG\;_KJ90V1PVG_\G#:/
M_P!B_K/_`*<[>O7V4.I5@&4\$'H:\#\0^.-#^'_QOTC4M?U".PM?["UB&/(+
M/-(=3@VQQHH+.YP<*H).#QQ5OQ7=?%7XG:/-=>';>7P'HT8WI;73HFL:JF?F
M0$ADLMR[MK-N<-MR$&:]*KAYU52FVHQY=WMN_O\`E\SFIUHTU-6N[O1;]"?7
MO%K?L^^)&_X5+K5Q9>+;QOM#^`;&W^VZ?J)/5YK4,HM,]YU:+WW]*^[/@)\2
MY_C)\'?"7C:YTZ/29M;L$NWL8YO.6%CD%0^!D<>E?(7P>T?PCI_A/[1X2L?L
MD=P["]:Y#&^-RIQ(MTSDN95;(.\G';C%?1?[#[?\8F?"_M_Q)H__`$)J^YR+
M%3JQG1;;4+:O?6_X=MSY#.,/"FX58I+FOMMT_$]THHHKZP^:'TWFDI>:`$I?
MXJ2B@!>:/X:.:/NT`.IE%%`"_P`-'-)10`4444`+S24OWJ2@`HI=U&Z@!**7
MF@&@!**?29%`#:*7=2Y%`#:*7=1NH`2BEW4;J`#^*DI=U+D4`-HIV12;J`&]
MJ\A^,/[2W@_X/W::1<S7'B'Q?<)OM/"VAH+B_D'9G7(6&/\`Z:2E5Z\GI6'^
MVUXD\4^$?V<M?O?!NN2>'-?EO=.L(-2C56:(7-_!;N1D''RRGYAAAU!!YKY$
M^'/B;2?A%)_87B[P\O@S6;^;,FO2W#7=EK,Y_P"6C7S_`#^:QR=DY#<X&:\7
M,L>\%!>SCS2>R_X&[^1ZV`P*QDGSRY8KJ>E>+K[Q_P#'S?\`\+`U+_A&O"DA
M^7P3X=NF5)5]+Z[&UY_>--D?J'ZUYWX6T:P\/_%;XA:=I=E;Z?86\?AM(;:U
MB$<<:^;-PJC@"O;`P8`@@@\@BO']+_Y+1\1_IX=_]&S5^;RQ^(QGM'7ETVZ+
M5=#[F.#H8505&-M=^KT[G=1_\AB/_L+O_P"DC5Q/Q4_Y);XR_P"Q>\0_SKME
M_P"0M'_V%W_])&KB?BI_R2WQE_V+WB'^=<6$_CP]5^:.NI_#EZ/\CT/P7_R)
M^@_]>%O_`.BUK:YK%\$_\B;H/_7A!_Z+6MKFO-J_'+U?YG73^%>@<T<T<U7O
M[^VTNSFO+VYBM+2%"\L\[A$C4=2S'@`>IJ(QYM$7\.I8YK!\8^.-"\`:2=2\
M0:G!IMJ6V1^8<O,YZ)&@RSL>RJ"3Z5PDGQ1U[XC,UI\-=-22PR5D\6ZQ&R6"
M]B;:/A[H]<$;8_\`;/2MSP;\']+\-:H-=U6ZN?%?BQE*MK>KD/+&#U6!``D"
M?[,8'N3UKO\`J\*.N(=G_*M_GT7SU\CE]K*II25_-[?+N8'VSQ[\6^+&.X^&
M_A9^MW<QJVM7:?\`3.,Y2U!'\3[G_P!E:[?P3\.]`^'MG+!HNGK!)<-YEU>2
MN9;JZ?N\TSDO(WNQ^F!72\T<U%3$RE'D@N6/9?J]W\_D7"BHOFEK+N_TZ(1:
M7FFLZQJS,0J@9))X`KR[4/C)/XHOI](^&VFIXJOHG,4^L32&+1[)N^^<`F9A
M_P`\X@Q]2M94:,ZU^5:+=[)>K+G4C3W?RZOT1Z'X@\1:7X5TF?4M7O[;3-/M
MUW2W5U*(XT'N3_+O7F?_``FWC'XJ?N_!5BWA?P^_7Q1K5L?/F7UM+1L$@]I)
MMJ^BM6EX?^#,$VK6_B#QKJ4GC3Q'"V^"2[C"6-BW_3M;9*H1Q\[;GX^]7I7-
M=/-1P_P>]+N]EZ+KZO[C'EJ5?B]U=EO\WT.-\#_"G0?`EQ<7UND^IZ[=#%WK
MFJ2_:+ZX]C(?NKZ(@51V%=ES1S2?C7'4K2K2YIN[.B$(P7+%60O-'-'-'-9%
M!S1S2+2\T`'-'-'-)^-`"\TFVEHYH`.:.:3\:-U`'@W[-?\`R>S\8?\`KR3_
M`-%V5?9M?&7[-3!OVV/C"5((^QH.#_TSLLU]&>,/C)INA>(%\+:#I][XV\<2
M*&C\-Z$HDGC!Z/<.2([:/I\\K*/3/2OZ#RY\N#IW_EC^2/QC'IRQ4[=W^9WS
MR+$C.[!449+,<`#U->80_%C6/B9J4^B_![0X_&-S#(8;KQ+=R&'0;!AP0UP`
M3<./^><`8^K+72Z%^S#X@^*#QZA\:=7BN--)#Q^`?#\SIIB#J!>3_+)>,.,K
M\D61]QAS7T=I.DV7A_3+;3]+LK?3M.MD$<%I:1+%%$@Z*J*`%`]`*ZI5?Y3G
MC2_F/%OA[^RII6CZY:^*_'^J3?$KQK;GS+>[U&(1V&FM_P!.5F"4BQQ^\;?*
M<??[5[Q2DT;JPO<WV#;69X@\.Z7XLT>ZTC6]-M=7TF[0Q7%E?0K-#,A_A9&!
M!'UK3W4;J0'R[KG[-_BSX2L][\'=5_M#0D^9_`/B2Z=K95[K8W9W/;GTCDWQ
M\\;!5/P3\8M'\6:Y-X<O[:]\)^-+9-]SX8UZ,07B#N\8R5GCXXDB9E/J*^K:
MX;XH?!_PC\9-%CT_Q;HL>HI`_FVMRI:*ZLY.TD$Z$/$XP/F1ATYR*UC4<3.5
M-2.(HKSW6?!/Q3^!.Z6W%Y\8O`T?.8U1?$=@GNHVQWR@=UV2^SFMSP'\2/#?
MQ,TE]0\-ZK%J,,;F*>(`I/;2#K'-$P#Q..ZN`?:NF,E+8YI1<=SIJ***H@8W
MW3]*^%/^"?\`_P`D?UG_`+#;?^D=K7W8WW3]*^$_^"?_`/R1_6?^PVW_`*1V
MM?(<4?\`(O?JCZCA[_>_DSZ;HHHK\9/U`****`"BBB@`I"`1C&0>U+10!YAJ
MWP;.BW]QK7P]U/\`X0_6)F\VXL5C\S2[YN_G6V0%8_\`/2(JWKNZ4NB_&8:7
MJEOHGC_2SX-UR9O*M[F67S-,OF_Z87.`-Q_YYR!7YZ'K7IU4=:T73_$6EW&G
M:K8V^I:?<+LFM;J)9(Y!Z%3P:]".(4URUUS>?VE\^OH_P.9T7!WI.WET^[H7
M>*6O)/\`A7OBSX6?OOA]?#6M!3D^$=<N&*QKZ6ET<M%[))N3T*UTW@CXM:'X
MTOI=)*W.B>)+==USH.K1^1>1#^\JYQ(GH\99?>HGA7RN=)\T?Q7JMUZZKS'&
MLK\DURO\'Z,[6N%\9?"+2/%&J#7+&:X\-^*HUVQ:[I+"*X('195(*3IT^20,
M/3'6NZHK"G6G1?-!V?\`7W_,UG"-1>\KGDJ_$SQ#\-&%M\2--2;2E^5/%VBP
MLUICL;J#E[<^K#='D_>7I6U\8-2L]8^`_CB^L+J&^LKCP]?R17%M()(Y%-M)
M@JPX(]Q7?LHD4JP#*1@@CJ*^0_CLNC:-HGC2T^$MQ?\`]H&PNO[?TS1T6718
MH3$WG-/N(CAFV;B!"=Y(^937MX*$,56BTN62:>GP[K?M^5SSZ\I8>$DWS)I^
MNW0^@-+_`.0+9_\`8-TG_P!&M6M<?\?%]_V%[?\`]%05D:3G^Q;//7^S-)_]
M&M6O<?\`'Q??]A>W_P#14%>94^-_UU.BG\*.`M[.WN?VBM!DF@BED@T'69(G
M=`3&W]HP#<I/0X9AD=B?6O9J\#UWQ=:>"_CUX>O=0CE&G-HVL0W-T@S'9H=1
M@Q++W$>X*I;^'>"<*"1[U'(DT:R1LKQN`RLIR"#T(-=..C)0I2>W+^K(PS5Y
MI;W?Y(X3Q=X=U'P[J\OB_P`,6YN+QU`U;1T(`U.)1@.F>%N$'W6Z.!L;^%D^
MB_V'6\S]D?X6M@C.C1G!X(Y:O,&^Z?I7J7[$(_XQ,^&'_8'C_P#0FK[#A>LZ
MD)I]+:^6OY'RW$%-1]FUUO\`H>YM24O-)7WQ\<%%.)I.:`$HI>:2@`HI<\4E
M`!13LBDW4`)12[J=0`RBBEYH`2BEW4Z@!NZDHHH`**7^&DH`*7FDHH`7/M24
M^F4`+NHW4E*M`!NH)I*?0`W/-&ZA:2@`I=U)10!\_?MU?\FYZC_V'-`_]/%G
M7AGQ*\065GI*:(^EP>(=4U@-;V>B3@,ESQ\S2Y!"PH""[D'`P`"Q53[1^WS-
M/;_LR:Y-:V_VNYCUC0WBM]X3S'&KV9"[CP,G`R>F:\9\#>#+C1IKK7-=N(]1
M\5:DJB[NHP?*@C!RMM`#RL29/NQ)9N3@?`\22C3J4JDNE[+N]/P/LLBYI4YP
M75K4\\\,_!_Q=\'=-CG\&:W%K>[$E_X=U;,=K(_I9RC<]L`/E5&WI@#.#EJI
M?#?Q--XJ^*'Q&N[G1M0\/W:'P]#/I^I1A9(W667."I*NIZAU)!%>_<UX_I?_
M`"6CXD?3P[_Z-FKY6GB98B%1U$G*V^SW6]M'^9]).C[-P4797VZ;,[J/_D,1
M_P#87?\`])&KB?BI_P`DM\9?]B_X@_G7;1_\AB/_`+"[_P#I(U<3\5?^25^,
MO^Q?\0?SK#"_QX>J_-&E7^'+T9Z'X)_Y$[0?^O"#_P!%K6SG/%>;S?%70?`/
MA'PS:7DLVH:W=:?!]CT33(C<7UU^[7[D2\A?5VPH[D5F?\(?XS^*O[SQA>OX
M1\./T\,Z+<_Z5<+Z7=VN"`>\<.!SR[5F\,VW.H^6-WJ^NO1;O\O,N-9)*$%S
M2LOEIU>R-/Q%\9K8:K<:!X.TV7QIXEA.R:WL9`EI9G_IZN3E(_\`<&YSV6JE
MC\';OQ9>0ZG\2]4C\3W4;"6#0[=#%H]FPY&(2<SL/[\N?95KT'PWX9TKPCH]
MOI6B:=;:5I\`Q';6L0C1??`[GN3R>]:?-3+$QIKEPZMY_:_X'R^\KV+EK5=_
M+I_P1B(L2*B*$10%55&`!Z`4_FD_AKG/&GQ"T#X>V,=QK>HI:F=O+MK95,MQ
M=2=DAB4%Y&Z<*#7'&$ZTE&*NV;2E&FKR=D='_%7">-/C!I/A?4QH>GV]SXG\
M5.NZ/0]'`DG4'H\S$A($_P!J0CVSTK!%OX^^+/-P]S\-_"K_`/+"%E;6;Q/]
MIQE+4$=EW2>Z&NY\&^`]!^'NEG3_``_ID.G6[-OE9,M)._=Y9&):1CW9B37;
M[.CA_P"*^9]D]/F_T7WF'/4J_`K+N_T1PL?PQ\0_$IA<_$G4D73"=R>$=%E9
M+(#J!=3</<GIE?ECR/NMUKU+3M.M-(L8+*QM8;*S@01Q6]O&$CC4=`JC@#V%
M6>:3FN>IB)UK)Z);):)?+]=S6%*-/7J^KW%YI-U+S1S7,:AS1S2<TO-`";J7
MFCFCF@`YI&HYHYH`-U+S2;:.:`%YI-U4M:UK3_#NFSZCJE[!IUA`-TES=2"-
M$'N33/"/A+QY\9MDGAZSD\%^%I.OB36[4BZN%];2T;!Y[238'HCBN_"X"OC)
M\M.-_P`CBQ&*HX6/-4E8I^)/&>E^%3;0W<LDU_=MLL]-LXFGN[M_[L4*`LWN
M0,#J2!S75^$/V??&_P`4-EWXQN9_`?AE^1H>FS@ZK=+Z3W"DK;@]TA);_IH.
ME>U_"OX!^%/A(LUSI=K)?:[<J!>:]J4GVB_N?9I6Y5?1%PH[`5Z5SWK]$R[A
MZCA[5*WO2_`^)QN=5:UX4?=C^)\0>%?^";4G@'XGZEJ'ACXEZEH7@O4K4P75
MI96D2:NP+JQB%YC`!V+^]V>;@8W9)>OJ_P"&OPG\)_!_0?[&\(Z);Z-9,WF3
M&(%IKF3O)-*Q+RN>[N2?>NQW4-7V/2Q\UUN'(I*7=24P"BBEW4`)2[J-U&Z@
M`YI***`%YKQWXK?LU>%_B;JP\1V<MWX.\<Q)L@\5:`RPW1`Z).I!2YCX'R2J
MPQTV]:]BSQ24`?'VL>,/&WP+?R/BOI*7OAU#MC\?>'('>QV]`;VV^:2T/3+_
M`#Q9/WUZ5Z-I6K66N:=;:AIMY!J%A<H)(;JUD$D4JGHRL"01[BO>9(UF1D=0
MR,,%6&017SMXP_9031=1NO$/P>U>/X?:U.YFNM$>$RZ#J+GJ9;4$>0YX_>P%
M3W*O6\:K6YA*DGL;#?=/TKX5_P""?_\`R2'6?^PTW_I':U]06/QBE\.Z];^%
MOB9H<OP]\47#>5:F[E$NF:FW_3G>`!')Z^6^R09^Y7QM^Q+\2=#\&^$;[PUK
M\[:/>WEZFH6\UV`L$D4EO;QH2^?DRR$*7VACPI8@@?-\20E5P+Y%?5;'O9#)
M4\7[[MHS[#HI`0>:6OQ<_40HHHH`****`"BBB@`HHHH`*YOQO\.]`^(5C%;Z
MU8+<20-YEK=Q,8KFU?L\,JD/&WNI'OFNDHJZ=25.2E!V:)E&,URR5T>2?:O'
MWPEXO([GXD>%DZ75NBKK-HG^W&,)=`>J;9/]EJO77[17@@Z9:3Z3J3^(M1O"
MR6NBZ3"TVH2.OWE:#AHMO<R;`O<BO3:\H\`V5O%\?OBK,D$:2M;:/ND5`&.8
MILY/O@?D*].G4I8A2G5CK%7TTOJEJK:>JM^IQRC4I.,:<M&[:ZVTOH9'B/P!
M\2/C!I;R:UK%OX*L&PT7ANQ+SFX7()2]N8W1B&`(*0E0,\L]5/%_B#3O#/P7
M\9^#;W0+;P7J,?A[41:6-K@V-XHMI"S6LH"ASW9&"R#DE<?,?>:\[_:&T2PU
MWX(^.(M0M(KM(-&O+F(2KGRY8X79'7T8$`@BML-C/:584Y*T>96MI;5??\]2
M:M#DA*<7>5G>^M_\OD3Z7_R!;/\`[!ND_P#HUJUKG_CZO_\`L+V__HJ"LG2_
M^0+9_P#8-TG_`-&M6M<_\?5__P!A>W_]%05Q5/XC_KJ:1V1PEG&LO[06E(ZA
MT;P]K2LK#((_M.WR"*WY/!&K^`6:Z\#R1R:;DO+X6O9"ML>Y^RR<FW;_`&.8
MCTVIDM6%I_\`R<-H_P#V+^L_^G.WKV"NK$U)4U32V<5=/9ZLBC!34N]WK]Q@
M^$_&%AXRTV6YLUFMYX)#!=V-VGEW%I,`"8Y%[-@@Y&0005)!!/M_[#__`":7
M\+O^P-'_`.A-7SUXJ\&ZC_;@\3>%[RWT_7?(%M=07D9:UU&)22B2[2&5E);;
M(N2NY@58'`^@_P!AW/\`PR5\+MW#?V-'D9SSEJ^PX94/WDH/1VTZH^6X@<K4
MU+=7U[GNNZC=24O-?>'QX<T?A0U+S0`VBBGT`,HHHH`7[U)3Z90`NZDI>:/X
M:`$I<XI**`%W4<T?A24`+GFDHHH`7=1NI*7=0`E+GVI**`%_"C\*2B@`I<^U
M)10`4N?:DI?PH`,^U'X4E*M`!NHS[4E+NH`^?OV[/^3<M1_[#F@?^GBSKSSF
MO0OVZ_\`DW+4O^PYH'_IXLZ\2\:>,I]#GL=(T>S75?$FI!C:6;OLCC1<;[B9
M@"4B3<N2`22RJH)/'Y[Q/3E4J48Q\S[;()*%.;?=&MXD\4:5X0TN34M8O8[&
MT0A=\F2SL>%1%&2[D\!5!)/`!KQGX?ZQJ&O?%+XCW^H:5)HIF/ATP6EPP,ZP
M^;+L:4#A';J4R=H(!YS7I7AOX<PV.J1Z[KUZ_B+Q*H(6_N4VQ6H/5+6')6%>
MV1EV'WG:N.TO_DM'Q'_W?#O_`*-FKY:A[.,:D8ZNV_S6R_5GT57GE*$I:*^W
MR>YW<?\`R&(_^PN__I(U<1\5?^25^,NW_%/>(>1]:[>/_D,1_P#87?\`])&K
MB?BI_P`DM\9?]B]X@_G6>$_CP]5^:+J_PY>C.*^%6G:C^SWX?M[O5O#R^(M&
MU""*>Y\6Z/"\VI1@J"!>PL6D=%!P'B+``?<6O??#?B;2/&&CP:KH>I6VJZ=.
M,QW-K('0^V1T([@\CO7G/A+Q9K/C[PSI-CX.D33](@M(8;KQ-<1"16=4`:.T
MC/$C`@@RM^[4C`$A!`:/V>+'P[--JW@W7M4\-^*)G,MUJCRFZBU%SR?M=NQ"
M.#S]P(5S\I'2NG%>SQ$VZ[Y:E_-KYKI\ON,*'/3BE37-'[ON?7YGKO-4M8UC
M3_#NFW&HZI>V^G:?;KOFNKJ41QQKZLQP!7DC?%SQU8ZPG@VY\#P77C>:!KFW
MN[:_5=(EMU94:Y9V_>H%9E!BV,WS``D<C9T?X,G6-1M]:^(&H_\`"8ZS"WFV
M]H\7E:78M_TPMLD%A_STD+/QP5Z5Q/"*C[U>5ETM9M^G2WFSJ5=U-*<;OST2
M]?,IM\1/%7Q2S#\/=/&DZ&_#>+M<MV$;KZVEJ<--[.^U/3=72>"/A+HG@[4)
M-8D:XUWQ-.NVXU[5G\Z[<=U4XQ$G^Q&%7VKM@,<`8%+S6<\2^5PI+EC^+]7U
M]-O(J-%7YJCYG^"]$'-'-)ZTO-<)T!S2;:7FD_BH`7FCFD_BI>:`#FD^[2\T
M<T`'-%'-'-`!S1S2-7/:EXTC77%\/:'I]WXI\4.H9=&TE1)*@/1YG)"0)_M2
M$9[;CQ6U.A.O)0IJ[(J5(48\TW9'0DA023@#DDUSNAZQK7Q.U"33/ASI2^(7
MC<QW&O7+F+2+-AP=TP!,S#_GG$&Y&&9.M>D>#?V5=1\7-'J'Q6U&*[M3AT\'
MZ/(RZ>OM<R\/='U4A8_]@]:^D-)TFST+3[>QT^TAL;.W01Q6]O&(XXU'`"J.
M`*^ZR_AN]JF*=O)?J?'XW/EK##KYGBWPX_98T?P[J5KXA\7WK>.?%4)\R&YO
MH@EG8O\`].MMRL>.F]MTA'5C7NZC:.!@445][1H4L/%0IQLCY"K6J5I<U1W8
MN?:C^*DI6KH,0S[4-244`+GVHS[4E%`"_A1GVH6DH`7\*/X:-U)0`4N?:DI=
MU`"4OX4E%`"_A244O\5`&!XN\'Z)X^T*\T+Q#I5GKFCW:;)['4(%FBD'NK`C
MW!Z@\BO.M)_94^&?A/P>WAOPQX3L/#VG,I5TM8]QFSG/G%\F;KC+DG'&0*]C
MI5[UC5HPK0<)JZ9=.I.G)3@[-'Q1XL_9[\7?"!GNO!EQ'<Z(O)T2\=VL@/2)
M\,]J?;#Q#H%'6LCPU\1-/US4/[)O()]!\0JI9M(U(!)F`ZM$P)29/]J-F`[X
M/%?=;*&&",@UY1\4_P!G?PM\3+%X;JPABEW^8C*I"K(.CKM(:-QV="".M?%9
MAP]SWG1=_+K_`)/YZ^9]5@\[<;1K:>?3[CQ6BN;\2>"?B%\%I]MQ!<>-?#JG
M"L67^T85_P!B0X2X`_NOLDP/O2$XJUX:\8:1XPLY+C2KQ;CR6\N>!U,<]N_]
MR6)@&C;_`&6`-?!XC!U</)J:V_K5;GV-'%4ZR3B]_P"M#:HHHKA.H****`"B
MBB@`HHHH`*\-M?"<_B3XZ?$FYT_5+G1M:L;?26M+R`EHP6BFW)+$2%EC;`RI
MYXRI4@$>Y5Y?X#_Y+Q\4_P#KWT;_`-%3UZ&$DX1J2C_+^J.6O%2<$^_Z'0>$
M?'DM_J3>'O$5HFB^*H8S(;97+07D8X,ULYQO3D94_.A(##E2T'QP_P"2+^/O
M^P#J'_I/)6WXN\'Z;XTTQ;34$D1XI!-:W=N_EW%I,/NRQ..58?D02"""0?)_
MBGXPU+PW\+/&WAOQB\?VV;0=0CTW7(T\NWU/_1I,(PZ17&!S'T;!*=U7?"PC
M5KPE35G=77S6J\O(BK)TZ<HSVL[/Y=3M]+_Y`MG_`-@W2?\`T:U'C#Q;H_@R
MSU34M:U*WTVTCU6`[IF^:0B*$[8T'S.Y[*H)/85YYH?CK7?B-IMI9_#S3%FL
MC865O-XHU9'CL('A+,WDI@/<D$X^7:F0<O7?>#?@OI7AW6#XAU>YG\5^+I.7
MUS50I>,D`$01@;(%P,80`XZDUK.C"BVZSL^RW^?1?/7R,H3E425):=WM\NYY
M_P"`?$FH:Y\<K75=:T6?PGILFE7UIHHU;,=QJ?GW<<[$1XQ$R"(_NV;S"&#;
M<`X^@JS/$7AO3/%NDS:9J]G'?6,N"T<@Z$'*LI'*L#@A@000""#7'Z;JFJ?#
MC6+'1=;O9=7\/7\HMM,UJY.9[>8_<MKINC;NB2\%CA6^8AGPK5%C;."LTK6\
MEV??O?Y&M.+P^DG=-[^;[^1Z$WW3]*]2_8@_Y-,^&'_8&C_]":O+6^Z?I7J7
M[$'_`":9\,/^P-'_`.A-7UO"F]7Y'S/$.U/YGN>ZC=245^AGQ0NZC=0/TI*`
M%W4ZF4O\5`"4N?:DI<^U`"4NZDHH`7=1NI*7=0`;J2BB@!=U)110`NZDI=U&
MZ@`W4;J-U)0`[K2;J2B@!=U&ZC[M&Z@!**7=0"*`$HI=U&Z@`SS1NHW4<4`.
MINZDI=U`'SK^WO'/-^S/K4=M,+:>36-#6*8IO$;'5[/#%>,X.#C/->1>$_`M
MGX5FN[UKN[U?6KP*MWJVHN'GF"YVJ`H"QH"S$(BJH))QDDGV7]NO_DW+4O\`
ML.:!_P"GBSKSWFOSWBFI*#IQ3T:?Z'VO#T4XSD^C0<UX]I?_`"6CXD?[GAS_
M`-&S5Z]--';Q/+*ZQQ("S.YPJ@<DD]A7SWJEIXJ\5?$'4?&?PU:.]T.9+0:A
M%JC+#!K+VTA:-;*7864`,^93\C':%R,L/C\#'FY[NR:M=[7NG:_G8^GQ,K<M
ME?79;[?H>P(/^)Q'_P!A=_\`TD:N)^*G_)+?&7_8O^(/YU/X-^)VE>*/$D&E
M7,5SH/B9=0:>;0M43RKI$^RNN]?X94R/OQEEY'(SBH/BI_R2WQE_V+WB#^=;
MT:4J6(A&:L[K\T9SG&5.3B[Z/\CT'P+"D/@GP_'$BQQII]NJH@P%'EKP`.E;
M>VL;P3_R)N@_]>$'_HM:Y?4O%FI^.M2N=#\'3BUM+>0PZEXF*!X[=APT-L#Q
M+,.A8Y2,]=S#97![-U*DNR;N^VITQFH0CW[?(RKC4+2Y_:BTVSAN89;JV\)7
MAG@1P7B#7=J5W#J,@$C/7%>K\UXOH?A'2_!?[0FBV.EP&-'\+:A+--*YDFN9
M3>6FZ661OF=SW8G/X`5[.U=&.Y4J7+MRK\V98>_O\V]W^@;:7FDW4O->8=@<
MT<T<T<T`'-'-%'-`!S1S1S1S0`<T<T<U5U+5+/1=/GOM1NX+&R@4O+<W,@CC
MC4=2S$@`?6B,7-VB#?+JRSMK&\3>,-)\(P0/J5UY<MR_E6MI"C2W%U)_<AB0
M%Y&]E!-3>$]!\<?&9D/@[3_^$>\-R?>\6:];LHD7UM+4[7E]I'V)T(\P5]"_
M"O\`9Y\*_"J=]3@BGUOQ-.FRY\1:NPFO91UVJV`(DSTCC"J/2OK,OX?K8FTZ
MWNQ_$^<QN<T</>-/WI?@>*^$?@?X\^*VRY\0RW'PX\+/R+&W=6UJ[3_;<92U
M!]%W2?[2'BOH_P"'OPS\,_"O0QI/A;2+?2K3<7D\I<R3N>LDLARTCGJ68DFN
ML^M%?HV#RZA@X\M..O?J?$8K&UL5*]27RZ"TNZC=0"*],X1*7[U&ZC=0`;J-
MU&>:":`#=244O\5`"44NZCB@!*7=1NHW4`&ZC\J-U&Z@`SFC\J2EW4`)2[J-
MU&Z@`W4E+Q24`+NHW4;J2@!=U&ZC=1NH`JW5I%?6[0SQ)-$XPR.H92/0@UX3
M\4_V4]&\87HUC0Y)O#WB&%=L-_8R>7*HZ[=V"&3/_+.0.A_NBO?^:3^5<-?"
M4<2K3C?SZG31Q%6@[TV?!>L:IXK^%-X;+Q]I336"?=\1:9;L8PO]ZX@&YD'K
M)&73J3Y8XKJ=/U*TU:Q@O;"ZAO;.=0\5Q;R"2.13T*L."/<5]=:QH=EKUJUM
M?6T=S$?X9!G'N#U!]Q7S;X]_9)GT>\NM=^&FIG0=0E8RSZ:Z"2SNVZDR0Y"E
MC_?0H_JS=*^$S#AZ4;SH:K^NG^7W'U^#SN,K0K:/^NI@45QL/CZ?0=6CT7QM
MIDGA+66<11O.Q>QNG["*<@`,>T<@1SV##FNRKXFK0J47::L?64ZL:BO%A111
M6)H%%%%`!7D?@K6+*']H[XEZ7)=1IJ%Q8Z5<0V['#21I'*'9?7!=,^FX5ZY7
MAJ^#8_&'QD^)R1W#:=JUG%HUUINIQ+F2TG$-P`P'\2D$JR'AE9@>M>C@U&4:
MBF[+E_5')B').#BM;_H>Y5F>)/#>E>,-#O-'UJQAU+2[Q#'/:W"[E<?T(Z@C
MD$`CD5D^!?&,GB:WN['4[=-.\2Z8PAU+3U8E48CY98R>6BD`+(WU!PRL!U-<
MC4J$[;-?U=?HSH3C4CW3/-;'6K[X1R6^D^(KA[[PFQ6#3_$$@&ZT[)!>8X`Z
M!9^`>`^&PS^D@@CCI4=U:PWUK+;7,,=Q;S(8Y(95#(ZD8*D'@@CC%><>7?\`
MP7^:);C5?`0^]$H:6ZT1?51RTML/[O+QCIN3A.C3%>4_P?\`D_S,M:.^L?R_
MX!Z969XD\.V/BS0;[1]2B,UE>1&*10=K#T96'*L#@AAR"`1R*N6-];:I907E
MG<175I.@DBGA<.DB$9#*PX(([BIZY(\\)76C1JTI+79GG.@^.KCPC-;^'/'$
MWV:_W""RUZ1=EIJHZ(2_W8YSQNB;&6R4W#I]+_L0,/\`ADSX8?\`8'C_`/0F
MKYQU#Q6WQ(U'4/!?@GPU_P`+&U8@V]_`NT:58@]1>W+`QIQG]VH>0XX2OK;]
MG;X8W?P7^"7@[P3?7<-_>:+8);3W%L6\IWR2VS=SM!.!G'`'`Z5^G\.T)PC*
MK.#CS6]'YI=#X'/*T)2C3C/FY;_+RN>E[J.*-U&ZOLSY@-U+D4FZC=0`-1NH
MW4;J`#=1NHW4;J`#=2Y%-I=U`!NHW4;J-U`!NI*4FC=0`;J-U&ZC=0`?PTE+
MNI*`"EW4ZF4`%%%/H`*93Z3(H`6F4O%)0`44NZG4`-W4E+GFDH`**?3=U`'S
M[^W7G_AG/4?^PYH'_IXLZ\\S@<G`KO/V]KVWTS]F?6;R[F6WMH=8T.669SA4
M5=7LR6)]``37SS>76L?%V`V-G:7>@>#9^+K4+M6@O=1B[QP1'#0QN.#(^U\$
MA5&0X_/^)J;G.DV[))W?W'V>03Y832U=UH,L[/\`X73=2:AJ!+^`X)2EAIX.
M$U=D.#<S_P!^'<"(X_NL!O;<"@'IB(L:*JJ%51@*HP`/2H[2TAL+6&VMH4@M
MX4$<442A510,!0!P``,8J;FO@JE3G=EI%;+^NK[GV,(<NKU;W?\`70YSQK\/
M]`^(>GQVFN:<EWY+>9;W*L8[BUD[/%*I#QL/52*\5^)?A?Q[X"^'_B:Q@\WX
MA>'KC1=1LH9B5BU:R\]/O2CA+E0P!++M?!)P]>_ZUK5AX=TNZU/4[N*QT^U0
MR37$[;411W)K@X=(U#XN3)=Z]:SZ7X-5@]MH4ZE)]2QR)+M>JQ]"L!Y/!D_N
M#T,'B)TK3GK!/KWWTZW]'ZG+B*4974?B:Z?=J8_A6?5/BOX9T>RLGN=%\%16
M<,5SJ"$Q76JD(`T<!X,<'4&7[S]$P/G/J^EZ79Z'I]MI^GVL5C8VT8BAMX$"
M)&@&``!P!5E%$:A54*H``4#``IW-<-:O[1VBK1[?Y]V=%.GR*[=WW/,+W_DY
M;1?^Q3OO_2RTKT[[U>.6_B?3]:_:JAL+&5KB32_"]Y!=2*I\M93=6C&,-T+*
M"I8#IN&>:]DYK?&1<8TDU]E?FS*@T^=K^9_H)]VEYHYHYKSCK#FCFCFCF@!-
MU'WJ7FCF@`YHYKGM9\:6NGZM#H=A:W?B'Q-<+N@T+2(_.NG4]&89"Q)_TTD*
MK[YXKOO!_P"RYKOCK9>_%#4%L]+;YE\'Z'<,(6'I=W(P\WNB;$['?UKVL#E.
M)QK]V-H]WL>5B\RH81:N[['GMAXBU3QYJTVB_#W1SXKU&%S%<W_F>5I=BW0^
M=<X(+#_GG&'?/!"YS7M/P]_93TNQO;37O'VH#QQXB@82P130^7IE@_8V]MD@
ML.TDA=_0@<5[;H/AW3/"VEVVF:/86VEZ;;H(X+2SB6**-1T"JH`%:7%?I&7Y
M+AL&DVN:7=GP^,S:OBO=3Y8]D(JK&H4`!0,`"EHHKZ,\07[M)12\4`&ZDHHH
M`7/%&ZCBC[M`"44O%)0`4NZCBDH`*7=1Q1NH`2BEW4E`"[J-U&ZC=0`E+NHW
M4<4`'%)110`NZCBAJ2@!6I*7=1NH`2GTF11D4`+129%)NH`=3*=D4M`'*>-/
MA[H/Q!TR>PUW3;>_MID,;+-&&RIZCD<CV.1[5\R^+?V</&/PJWWG@"[_`.$A
MT!,LWAO5)6+1+Z6\WS-'[(=Z=`!&.:^P<GZTO7M7DXO+J&+34XV?<[\/CJV%
M:Y'IV/A;PS\0--\17TNF.EQH^O0+NGT74T$5U&.A8+DB1,\;XRR^]=-7O7Q2
M^!'A'XM6:QZUIJB\B;S+?4+<F*XMY.SI(I#*W^TI![9KYQ\6?#OXB?!;S)+F
M&;X@^%(^1?6J*-4M4_Z:1C"S@>J[7]I"<U^>YAD%;#WG2]Z)]M@\XI5K1J:,
MU**R?#?BK2?&&G_;='OHKV!6,<FS*O$XZI(APR..ZL`1W%:U?*RBX.TE9GT4
M9*2N@KR_P+_R7;XI_P#7MH__`**GKU"O+_`I_P"+[_%(9Y^S:/\`^BIZZ</\
M%3T_5'/5^.'K^AT7C;P7<:Q<VNN:%<QZ9XJT]66UNI%)BN(R<M;3@<M$Q`/'
M*-AEY!!E\&^.[?Q4UQ8W-O)H_B*R`^W:/<L#+#G@.IZ21-@[9%X/3@@J.IKG
MO%O@73/&4=O)<^=9ZE:$M9ZI8R>5=6K'J4?'0\91@5;HRD5,9QE%0J=-GV_S
M1<H.+YH?-=_\F=#17F<GQ*G^&,CV/Q"O;:*T\LO9>(XHS'%>`$`Q21C.RXY&
M%7(DY*`$%!V?A'X<_$WXY[)K:"Y^%?@B3DZIJ5N#K=ZA_P"?>U;*VP(Z/,"_
M((C[UZ.%RG%8J?+35U_-T^_]#AQ&8X?#QYIO7MU^X\XUS4H/A+XTLK#PNTFK
MRZQ*SOX$TZ)I[IW.2;BSC0'R@3]\/MB.2VY&W%O9?"'[+OC+XK>7>_%34&\+
M^'W^9?!?A^[/GS+_`';Z^3!.><Q0;1ZR-7O'PC^!7@WX*:?/!X7TCR;R[(:^
MU>\D:XU"^?\`OSW#Y=SGG!.T9^4`<5Z*?:OT?!Y-1H6G5]Z:ZM?H?#XO-JU>
M\:?NQ[(P_"/@W0_`&@6FB>'-(L]#T>T7RX+&P@6*)![*HZGN>I/)K?XHR*,B
MOHSPQ/XJ5J3=1NH`2BBEW4`)3Z;NHW4`)13LBDW4`)2M3J;Q0`>M&ZESS2;J
M`$I?X:.*-U`!]VDIV12;J`$HI>*2@`HHHH`***?0`RBBEXH`2BBB@`HHI]`#
M***?0`RBGTR@#B/B]\+-(^-/@#4_"6N37EM8WS0N+BPE$<\$D,R312(Q!&5D
MC1L$$'&""*^4?&'AGXC_``&\Q_%=@_CSP?'R/%GA^T/VNU3UO;%<G`&<RP;E
MXR42ON/\*4CTKSL9@:..AR5HWML^J]#MPN,JX27-3?JNC/BOP_XDTKQ9I-OJ
MNBZC;:IIUP-T5U:2B2-OQ'<>G:H/%7BS3/!NDMJ&J3&.(N(HH8D,DUQ*WW8H
MD'+NQX"@9KU?XG_LBZ%XDUB[\3>!=0?X<^,YSYD]YIT(>PU%_P#I\L\A)"?^
M>B[).?OGI7S1?6FJ_"CX@F\^,VEOI.L2O]ET?Q$K^?X?5&`!2VFP/L\CD$L)
MPKMPH9E`%?GF+X>J85NI&\H+MO\`/_,^WPN=4L0E"7NR??8V='\):GXQU2U\
M1>,H%A%NXFTOPZ'#Q6+?PRS$<2W'ORL?1<G+GT#FFJXD565@RL,@@\$4[FOE
M:E1U)Z[+9=%_7WGT,(J*NO\`AQ&KA_&WB:_O-4C\(^&)A'KUU&);N^"AETFU
M)(,S`\&1L$1H>K`L1M1J;KWCN\UC5+CPYX,2*_UB)O+O=3E!>RTKU\P@_O)<
M=(5.>FXH#D[O@_P=9^#=-DM[>26[N[B0W%[J%T0UQ>3$`&21@!S@````*`%4
M```;QBJ*YZBUZ+]7Y=EU,G)U7RPVZO\`1>9YUI'AO3_"/QZ\-Z5ID)AL[?PE
M?`;F+.[&]M2SNQY9V8EF8\DDD]:]B:O,;_\`Y.6T7_L4[W_TLM*]/YK3&2<U
M3D]W']63ATH\Z7=_D@YHI&I>:\TZ@YI%J&]O;?3K2:ZNYXK6VA4O)-,X1$4=
M2S'@#W-9GA.S\8_&20)X!TQ+/16.'\7:U$Z6>.YMH>'N3Z-\D?0AVZ5VX7!5
ML7+EI1NSDKXJEAH\U65A_B3Q7I/A"Q6ZU:]2TCD<1Q)@O+.YZ)'&H+2.>RJ"
M3Z5K^$?A!\0/BYLN+\7'PU\)OSF15?6KQ/\`93E+52.[;I,'I&17L_PK_9O\
M,_#2^&M3&X\4>+F3;)X@UG;)<`'JL*@!($_V(PH]<GFO7*_1,NX=I4;5,1[T
MNW0^,QN=U*MX4=%WZG%_#7X2>%?A+I+V'AG28[%96\RYN6S)<W4G>2:9B7D8
M^K$FNTI/K3N/I7V$8QIKEBK(^7E)R=Y.[$HI>*2M"0I>*2EXH`/XJ2BB@`HH
MI>*`$HHHH`***7B@!**7BDH`5J2EXI*`"BE_G0M`"4444`%%*M'%`"44O%'%
M`"444O%`"4NZCBDH`7BDI6I>M`#:*=D4V@`I>*=3*`%W4E+Q24`%#*&!R,CI
MBGTWB@#Q'XH_LN>'/'6H2:[H\TWA'Q8J[4UC20J&0#HDT9!25/\`9<$#)(`/
M->"^)+CQ7\'[C[/\1=*5=-!VQ^*M(C9]/<>LZ<O;'U)+(.I=<XK[FJO>6<-]
M;O!<Q)/%(,-'(H96'H0>M?/X[)L-C5>UI=T>OA,TKX5VO='Q_:W<-_;17-M-
M'<6\JAXY8F#(ZGD$$<$'UKQ2Q\!Z5XR^/'Q+FO!<VM]:VFDBUU"PN'M[FWW1
M39VNA!P2`2K94X&0:^H/''[)::?<7&L?"[4T\)WTC&6;0[A#+I%TQY)\H$&%
MB?XXB,DY8-C%?+?AG4O'&E_'_P"(F@)\.=6O_&UU;Z4J:392J]FBI',#/)>D
M"..$[AAG`<]`A(Q7QO\`8N+PLIQIJ]U9->J/JUFF'Q$8.;M9ZW]#O_`?BRY^
MQZII'B6YBCUW02%O;E\1)<6Y!,-V.RJZJ<]E=)%Z+4OAG6?%GQKNVL_A3HT5
M]I@<QS^--85XM'A(.#Y&,/>..>(L)G&9!7IG@?\`8S_X2*^@UWXR:C;>+;U=
MKQ>%]/5HM$M<'*B13\]XP))S-A,DXC'6OIVTLX-/M8K:VBCM[>%0D<42!410
M,!5`X``[5[F#X=IJ7ML3J^RV_KR/)Q6>3<?9T-%W>YXO\)_V4?#7P[U>#Q-K
MMS<>//':#CQ!K2*?LQ/5;2`?N[9?]P;C_$[5[G10WW17V$(1IQ48*R71'RLI
M2J2<I.[84NZDI];$C>*-U)3Z`&4O%)10`44K4<4`)1110`44[I2T`,HHHH`*
M*7BG4`,I211Q24`+Q0U'%.H`912[:-M`!]VDI=M)0`^BF[:7:*`&T^F[:-M`
M"4O%&VC;0`E.XIM+MH`/XJ%H`HXH`2BEQQ1MH`/X:=3=M&V@!*H:QHUAXBTN
MZT[5;&WU'3KJ,Q3VEW$LL4J'JK(P(8'T(K0VT`4`?)GC#]D/6/`;2ZG\&M4C
MMK$$O)X&UZ9WTY^Y%I/\TEH3SA?GBR?NJ.:\-O/$^I^//'+^"/$D6I?#B>VM
MQ+>:#>O]GU#4V)(98)D.UK90!F2!BS;L90`AOTA;FN.^)OPC\)?&+0?[%\8:
M):ZU9*WF0M*"LUM)VDAE4AXG'9D(/O7S^,RG#XENI%<L^Z7XV/9PN:5\/:$G
MS1[/]#YAT71=/\.Z7;Z=I5E!86%NNV*VMHPB(/8"KM4_&'P0^)7P6W7/AV2[
M^*_@V/DV,[(OB"Q3_8<[4O5`['9+TY<UYUJ?C:W^+UI:^'_"UW.L%W*\>NW`
M1[>YTR"/'FV\B,`\4\A(C`(!"F1Q]T9_.<9E.*PU3]ZO=?VMU_PY]QALQP^(
MA^[W_EV91@\3:1KW[4%G;Z;J=IJ$UCX6OHKI+699#`YN[7Y'VD[6XZ'FO8>:
M\EATFQT']H;P[8Z;9P6%C;^$;Y(K:VC$<<:B\M,`*.!7=Z_XUL-"O[;2XXKG
M5]?NQFTT32XC/>7'N(Q]U<]7<J@[L*Y\32=25*-)-^ZO7=]CHI5%",Y5&EJ_
MT-[;7.0^)[[Q5KDV@>!]'E\7:["WEW'V=_+L;!O^GFY(*H1_<4-)_L=Z[SPC
M^S3XH^(FR]^(U\WA[1&^9?"NAW)\Z5?2[NUP3GO'#M'4%W%?2/A?PCHW@G1;
M72-`TRUTC2[9=D-G9PK%$@]E`KZ7+^')2M4Q+LNW4^?QN>QC>&'5WW/#_`G[
M)MM)=6NM?$K4(_&6JQ,LL.E+&8](LG'(*0$GSG!Z22EB#RH7I7T-%$D,82-0
MB*,*JC``]!4G'KBEVFOO\/AJ.%AR4XV1\;6KU,1+GJ2NP:DI>*.*ZC`-U'%)
M10`44NVC\:`#BCBC;1Q0`E+Q24NV@!**7;1MH`.*.#1MH_BH`-U'%&VC;0`E
M%+MI*`%XHXHVT<4`)2\4;:-M`!Q24NVC;0`E+Q1MHXH`2EXHXHVT`)12\4;:
M`$HI=M&V@!U,I=M&V@!U,I=M&V@!**7;1Q0`?PT?Q4;:-M`!_%3J;MHVT`.I
ME+Q1MH`=30HR2!R>M'%&V@!U%-VT;:`$HI=M&V@!U,I<<TE`#Z92[:-M`#J*
M;MHVT`'\-)2[:-M`#J92[:-M`#J912\4`)3LBFTN.*`$HI>*-M`"444O%`"4
M^DVBD`H`-M'%)10`4444`%.XIM*U`!MIU,HH`?3***`"BBB@!?XJ2E_BH6@!
M*7BDHH`7^&DHI?XJ`#BDHI1RM`"BFT44`(JUY#\8OV9_"'Q@OEUB:.X\.>,8
M$V6OBG0W%O?Q@=%<X*SQ_P#3.4,O7`!YKU^DQ6<HQFG&2NF5&3B^:+LSX1L/
MV2_C-JGQTLFU[Q%I=IX;L]#N;(^,=%@475VKW$#B+[+(Q%O.1&27'FQX!Q@D
M`?6?PQ^#/A+X1V$T'A[3!#=7!#7FI7+F>]O'_OS3OEW/U.!V`%=Y3?XJYJ>$
MHTG>$$G_`%_F;U,56JJTY-DM-VTE+Z5VG,)1110`I%)12_Q4`&VCBDHH`5J2
MBB@`HHHH`*4BC^*DH`7CUH_&DHH`7;2444`+MI***`%_AH]Z2E_AH`-M''K2
M44`+C-)110`4444`*M'W:2B@`HI?XJ2@`I=M#4E`"\4<4E%`!2[:2B@!>*2E
M6DH`7CUI***`%X]:7:*;10`[:*3;244`+]ZC;24K4`'%&VC&:2@!=M"T;:=0
M`W;1MI*7[M`"44NVDH`***?0`WBC;244`+MH^M)10`NVAJ2B@`IW%-HH`*7;
91MHVT`+M%-HHH`*7BDHH`**7;1]Z@#__V0``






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