#Version 7
#BeginDescription
Version 1.7   23.03.2006   dr@hsb-cad.com
 - Fräslinie unter Pfette, benötigt 'hsbFräslinie'
Version 1.4   21.03.2006   dr@hsb-cad.com
   - Überschnitt und Länge der Sägelinien angepaßt
   - bei bündigen Wandabschlüssen nur eine durchlaufende Sägelinie
Version 1.3   20.03.2006   dr@hsb-cad.com
   - automatische Tiefenberechnung der Sägelinien in Abhängigkeit der Pfettenbreite
Version 1.2   20.03.2006   th@hsbCAD.de
   - verwendet deutsches Satelliten-TSL 'hsbSägelinie'
Version 1.1   09.03.2006   dr@hsb-cad.com
   - erzeugt an beiden Wandenden vertikale Sägelinien in den Zonen 2 und -2,
     wenn die gewählte Wand eine Pfette mit dem Stabcode 'P' beinhaltet
   - Anwendung im Model oder über Detailbibliothek möglich
   - benötigt TSL 'hsbSägelinie' in der Zeichnung




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 6
#KeyWords 
#BeginContents
/*
Version 1.7   23.03.2006   dr@hsb-cad.com
 - Milling property fixed
Version 1.6   22.03.2006   dr@hsb-cad.com
 - Milling lines will have an offset from plate
Version 1.5   22.03.2006   dr@hsb-cad.com
 - Milling lines added (using tsl hsbFräslinie)
Version No. 1.3 , 2006-03-20, David Rueda (dr@hsb-cad.com), TSL Team, Quito, Ecuador.
  - All depths will be calculated automatically
 Version 1.2   20.03.2006   th@hsbCAD.de
   - uses german satellite tsl 'hsbSägelinie' instead of 'hsbSawline'
   - tsl 'Hus Vertical Sawline' renamed to 'HuS KniestockSenkrechteSäge'
Version No. 1.1 , 2006-03-09, David Rueda (dr@hsb-cad.com), TSL Team, Quito, Ecuador.
Version No. 1.0 (Initial), 2006-03-09, David Rueda (dr@hsb-cad.com), TSL Team, Quito, Ecuador.
*/



// basics and props
	U(1,"mm");


// bOnInsert
	if(_bOnInsert){
		_Element.append(getElement());
		return;
	}

// declare standards
Element el = _Element[0];
if (!el.bIsValid())//Is an element existing?
{
	eraseInstance ( );
	return;
}

CoordSys cs;
Point3d ptOrg;
Vector3d vx,vy,vz;
cs = el.coordSys();
ptOrg = cs.ptOrg();
vx=cs.vecX();
vy=cs.vecY();
vz=cs.vecZ();
	
//Preparing for cloning tsl
TslInst tsl;
String sScriptName = "hsbSägelinie"; // name of the script for sawLines
String sScriptName2 = "hsbFräslinie"; // name of the script for milling
Vector3d vecUcsX = _XW;
Vector3d vecUcsY = _YW;
Beam lstBeams[0];		
Entity lstEnts[1]; lstEnts [ 0 ] = el;
Point3d lstPoints[1];
int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];
double dMillingOffset = U(100); // Offset from plate for milling 

//Collect beams
Beam arrbm [] = el.beam();

//Looking for top beam
Beam bmTop;
for ( int i=0; i < arrbm.length(); i++ )
{
	String stCode = arrbm [ i ].name ("beamcode").token (0);
	stCode.makeUpper();
	if( stCode == "P" ) 
		{
			bmTop = arrbm [ i ];
			break;
		}

}
if ( !bmTop.bIsValid())
{
	reportMessage ( "\n"+T("No Beam with P code was found"));
	eraseInstance();
	return;
}

//Find first point (highest of down sawline, lowest of up sawline)
double dOffset = 0;
double dbmTopH = bmTop.dD ( vy );  //Get top beam height
double dDist = vy.dotProduct ( ( bmTop.ptCen() - vy * dbmTopH * .5 ) );//Half of top beam height projected to vy
Point3d ptMiddle = el.ptOrg() + vy * ( dDist - dOffset );//Common point between up and down sawLines
Point3d ptDown;//Lowest point of down sawLine
Point3d ptUp;//Highest point of up sawLine

int arriZones [] = {-2, 2 }; // Zones where sawline is needed

//Finding depths
double dLeftDepth [0];//Z_2, dDepthLeftZ2;//Depth left in sawlines for zones -2, 2
Body bdPlate = bmTop.envelopeBody();
Point3d ptarrPlateExtr [] = bdPlate.extremeVertices ( vz );//Extreme points of Plate along vz of wall (index [0]=front, index [length - 1]=Back
dLeftDepth.append ( el.zone ( arriZones [ 0 ] ).dH( ) - abs( vz.dotProduct ( ptarrPlateExtr [ 0 ] - el.zone (arriZones [ 0 ] ).ptOrg( ) ) ) -U(0.1) );//Zone -2
dLeftDepth.append ( el.zone ( arriZones [ 1 ] ).dH( ) + el.zone ( 0 ).dH( ) );//Zone 2
double darrDepth [] = { dLeftDepth [ 0 ], el.zone ( arriZones [ 0 ] ).dH( ), el.zone ( arriZones [ 1 ] ).dH( ), dLeftDepth [ dLeftDepth.length() - 1 ] };//Depth for sawLines

for(int i=0; i<arriZones.length(); i++) //Loop for every zone
{	
	double dMaxH, dMinH = 20000;//Highest and lowest point
	Sheet sh [] = el.sheet ( arriZones [ i ] ); // Collect all sheetings from zone 

	// collect all vertexPoints of all sheets of this zone
	Point3d ptSh[0];// will store these points
	for (int s = 0; s < sh.length(); s++ )//Loop for every sheet of zone i	
			ptSh.append(sh[s].plEnvelope().vertexPoints(TRUE));
		
	// order them along a line
	ptSh = Line(ptOrg, vx).orderPoints(ptSh);
	// now we know index 0 = left most : ptSh[0]
	// index length()-1 = right most : ptSh [ length()-1 ]
	
	// collect all vertexPoints of Plate
	Body bdPlate = bmTop.envelopeBody();                                               //////////////////////CHECK
	Point3d ptBm[0];// will store these points
	ptBm = bdPlate.extremeVertices(vx);
	// now we know index 0 = left most : ptBm[0]
	// index length()-1 = right most : ptBm [ length()-1 ]
	
	// loop 2 times, left and right
	int nLeftRight = 0; //Left & right for sheeting
	int nLeftRightPlate = 0; //Left & right for plate
	for (int b = 0; b < 2; b++ )//Loop for every side: 0 for most left & ptSh.length()-1 (most right
	{
		ptSh[nLeftRight] += -vy * vy.dotProduct ( ptSh[nLeftRight] - el.ptOrg ( ) );//Realign left & right points
		Body bd (ptSh[nLeftRight], vy, vx, vz, 20000, 30, 2000, 0, 0, 0);//Body in extreme point
		for (int s = 0; s < sh.length(); s++ )//Loop for every sheet of zone i
		{
			Body bdSh = sh [s].envelopeBody();
			if ( bdSh.intersectWith( bd ) )//will find sheets at edge
			{
				//Get highest (index 0) and lowest (index 1) points of sheets on the ends
				Point3d ptExtr [] = bdSh.extremeVertices( -vy );
				double dMydist=vy.dotProduct ( ptExtr[0] - ptOrg );//Distance between highest point and ptOrg
				
				if (  dMydist > dMaxH )//Is the highest point
					dMaxH = dMydist ; 
				
				dMydist=vy.dotProduct ( ptExtr[1] - ptOrg );////Distance between lowest point and ptOrg
				if (  dMydist < dMinH )//Is the lowest point?
					dMinH = dMydist ; 
				
				int iSign = arriZones [ i ] / abs ( arriZones [ i ] );//Getting sign from zone
						
				//Realign points
				ptUp =  el.ptOrg () + vy *  ( ( vy.dotProduct ( el.zone ( arriZones[i] ).ptOrg() - el.ptOrg() ) ) + dMaxH ) + vx * ( vx.dotProduct (  ptSh [ nLeftRight ] - el.ptOrg ( ) ) );
				ptUp += vz * iSign * ( vz.dotProduct ( ptUp - el.zone ( arriZones[i] ).ptOrg ( ) ) );
				ptDown = el.ptOrg () + vy *  ( ( vy.dotProduct ( el.zone ( arriZones[i] ).ptOrg() - el.ptOrg() ) ) + dMinH ) + vx * ( vx.dotProduct (  ptSh [ nLeftRight ] - el.ptOrg ( ) ) ) + vz * ( vz.dotProduct ( el.ptOrg() - el.zone ( arriZones[i] ).ptOrg ( ) ) );
				ptDown += vz * iSign * ( vz.dotProduct ( ptDown - el.zone ( arriZones[i] ).ptOrg ( ) ) );
				ptMiddle += vz * ( vz.dotProduct ( el.zone ( arriZones[i] ).ptOrg ( ) - ptMiddle ) ) + vx * ( vx.dotProduct ( ptUp - ptMiddle ) ); 


				PLine pl ( iSign * vz );//Parameter for up sawLine constructor when 2 sawlines are needed
				pl.addVertex ( ptUp );
				pl.addVertex ( ptMiddle );
				PLine pl2 ( iSign * vz );//Parameter for down sawLine constructor when 2 sawlines are needed
				pl2.addVertex ( ptMiddle );				
				pl2.addVertex ( ptDown );	
				PLine pl3 ( iSign * vz );//Parameter for sawLine constructor when only 1 sawline is needed
				pl3.addVertex ( ptUp );
				pl3.addVertex ( ptDown );	
												
				//Parameters for clone tsl		
				lstPropInt.setLength ( 0 );
				lstPropString.setLength ( 0 );					

				lstPropInt.append ( arriZones [ i ] );//Zone for cloned tsl			
				lstPropInt.append ( 1 );//Tooling index for cloned tsl				

				
				int iSide;//Side for sawLine
				String strSide;//Side for sawLine

				if ( nLeftRight == 0 ) //Left side of wall
				{
					if( vx.dotProduct( ptSh[ nLeftRight ] - ptBm[ nLeftRightPlate ] ) >= 0 ) // Plate is bigger than sheeting, 2 SawLines are needed 			//Check
					{	
						//Up SawLine
						strSide = T("Left");									
						lstPropString.append ( strSide );	
						lstPropString.append ( T("Against course") );	
						lstPropString.append ( T("Yes") );							
						
						lstPoints.setLength ( 0 );	
						lstPoints.append ( el.ptOrg ( ) );	
						lstPoints.append ( ptMiddle );						
						lstPoints.append ( ptUp );	

	
						lstPropDouble.setLength ( 0 );
						lstPropDouble.append ( darrDepth [ 0 + 2 * i ] );//Depth for cloned tsl					
						lstPropDouble.append ( 0 );//Angle for cloned tsl					
						
						tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,lstPropInt, lstPropDouble,lstPropString ); 
						
						//Down SawLine
						lstPropString [ lstPropString.length() - 1 ] = T("No");
						lstPoints.setLength ( 0 );	
						lstPoints.append ( el.ptOrg ( ) );	
						lstPoints.append ( ptDown );	
						lstPoints.append ( ptMiddle );	
						
						lstPropDouble.setLength ( 0 );
						lstPropDouble.append ( darrDepth [ 1 + 2 * i ] );//Depth for cloned tsl					
						lstPropDouble.append ( 0 );//Angle for cloned tsl					
						
						//Create sawLines
						tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,lstPropInt, lstPropDouble,lstPropString ); 
						//Create Milling
						lstPropDouble.removeAt(lstPropDouble.length()-1);
						lstPoints[1] = ptMiddle - vy * dMillingOffset;
						tsl.dbCreate(sScriptName2, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,lstPropInt, lstPropDouble,lstPropString ); 
					}
					else // Sheeting is bigger than plate, only 1 SawLine is needed
					{
						strSide = T("Left");									
						lstPropString.append ( strSide );	
						lstPropString.append ( T("Against course") );	
						lstPropString.append ( T("Yes") );							
						
						lstPoints.setLength ( 0 );	
						lstPoints.append ( el.ptOrg ( ) );	
						lstPoints.append ( ptDown );						
						lstPoints.append ( ptUp );	

						lstPropDouble.setLength ( 0 );
						lstPropDouble.append ( darrDepth [ 0 + 2 * i ] );//Depth for cloned tsl	                 //CHECK				
						lstPropDouble.append ( 0 );//Angle for cloned tsl					
						
						tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,lstPropInt, lstPropDouble,lstPropString ); 
						
					}
					
/*					This part is for creating sawLines in this tsl, without calling new tsl: "hsbSawline"	

					ElemSaw elS ( arriZones [ i ], pl, darrDepth [ 0 + 2 * i ], 1, iSide, _kTurnAgainstCourse, _kNoOverShoot );
					ElemSaw elS2 ( arriZones [ i ], pl2, darrDepth [ 1 + 2 * i], 1, iSide, _kTurnAgainstCourse, _kNoOverShoot );
					el.addTool ( elS );
					el.addTool ( elS2 );
*/
					
				}
				else//Right side of wall
				{
					if( vx.dotProduct( ptBm[ nLeftRightPlate ] - ptSh[ nLeftRight ]) >= 0 ) // Plate is bigger than sheeting, 2 SawLines are needed 			//Check
					{	
						//Up SawLine
						strSide = T("Right");			
						lstPropString.append ( strSide );	
						lstPropString.append ( T("Against course") );		
						lstPropString.append ( T("Yes") );		
						
						lstPoints.setLength ( 0 );	
						lstPoints.append ( el.ptOrg ( ));	
						lstPoints.append ( ptMiddle );						
						lstPoints.append ( ptUp );	
					
						lstPropDouble.setLength ( 0 );
						lstPropDouble.append ( darrDepth [ 0 + 2 * i ] );//Depth for cloned tsl					
						lstPropDouble.append ( 0 );//Angle for cloned tsl					
	
						tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,lstPropInt, lstPropDouble,lstPropString ); 
						
						//Down SawLine
						lstPropString [ lstPropString.length() - 1 ] = T("No");
						lstPoints.setLength ( 0 );	
						lstPoints.append ( el.ptOrg ( ) );	
						lstPoints.append ( ptDown );	
						lstPoints.append ( ptMiddle );	
	
						lstPropDouble.setLength ( 0 );
						lstPropDouble.append ( darrDepth [ 1 + 2 * i ] );//Depth for cloned tsl					
						lstPropDouble.append ( 0 );//Angle for cloned tsl					
	
						//Create sawLines
						tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,lstPropInt, lstPropDouble,lstPropString ); 
						//Create milling
						lstPropDouble.removeAt(lstPropDouble.length()-1);
						lstPoints[1] = ptMiddle - vy * dMillingOffset;
						tsl.dbCreate(sScriptName2, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,lstPropInt, lstPropDouble,lstPropString ); 
					}	
					else // Sheeting is bigger than plate, only 1 SawLine is needed
					{
						strSide = T("Right");									
						lstPropString.append ( strSide );	
						lstPropString.append ( T("Against course") );	
						lstPropString.append ( T("Yes") );							
						
						lstPoints.setLength ( 0 );	
						lstPoints.append ( el.ptOrg ( ) );	
						lstPoints.append ( ptDown );						
						lstPoints.append ( ptUp );	

						lstPropDouble.setLength ( 0 );
						lstPropDouble.append ( darrDepth [ 0 + 2 * i ] );//Depth for cloned tsl	                 //CHECK				
						lstPropDouble.append ( 0 );//Angle for cloned tsl					
						
						tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,lstPropInt, lstPropDouble,lstPropString ); 
						
					}

/*					This part is for creating sawLines in this tsl, without calling new tsl: "hsbSawline"	
	
					ElemSaw elS ( arriZones [ i ], pl, darrDepth [ 0 + 2 * i ], 1, iSide, _kTurnAgainstCourse, _kNoOverShoot );
					ElemSaw elS2 ( arriZones [ i ], pl2, darrDepth [ 1 + 2 * i], 1, iSide, _kTurnAgainstCourse, _kNoOverShoot );
					el.addTool ( elS );
					el.addTool ( elS2 );
*/
				}

			}
	
		}
			
	nLeftRight = ptSh.length()-1;
	nLeftRightPlate = ptBm.length()-1; 
	}	
}

assignToElementGroup ( el, TRUE, 0, 'E' );

eraseInstance();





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
M"`($`8X#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`.52QXH
M`D5`O/4TK@.I`%`!0`4`%`!0`4`%`!0`A8`?TH`8S%OI3`2@:0H%(M1%H+"@
M`H`BJC`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`D6/^]Q[4K@2`8&!2`*`"@`H`*`"@`H`*`"@`[9H`8S]
ME_.F`SZT`*!1<M1%I%VL+0,*`%"DTKB'CCI2%<K5H9!0`4`%`!0`4`%`!0`4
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
<`%`!0!%/_#5Q+@0U9H%`!0`4`%`!0`4`%`#_V5T_
`



#End
