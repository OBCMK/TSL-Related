#Version 8
#BeginDescription
Macro to display a bearing reaction generated from a DXI/DXX import from Alpine's View Truss software.












#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 0
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
Unit(1,"mm");

Vector3d reactionVector(_Map.getDouble("RX"),_Map.getDouble("RY"),_Map.getDouble("RZ"));
Vector3d trussNormalVector(_Map.getDouble("NX"),_Map.getDouble("NY"),_Map.getDouble("NZ"));
Vector3d vZ;
double vecZOffset = 0.0;

// If no vectors definded in map then we are using the new modelmap. Vector are in the coord sys.
if ( _Map.getDouble("RX") == 0.0 &&_Map.getDouble("RY") == 0.0 && _Map.getDouble("RZ") == 0.0 )
{
	CoordSys coord = _ThisInst.coordSys();

	trussNormalVector= coord.vecX();
	vZ= coord.vecZ();
	reactionVector= -coord.vecY();
	vecZOffset = _Map.getInt( "Plies" ) * _Map.getDouble( "PlyWidth" ) / 2.0;
}


reactionVector.normalize();
trussNormalVector.normalize();
Display disp(-1);

double dReactionMagnitude = _Map.getDouble("ReactionMagnitude");

int nMetric = ( U(1,"mm") == 1.0 );

int nShowItem = dReactionMagnitude > 0.0 && ( _Map.getInt( "InfillType" )  == FALSE || _Map.getInt("ReactionsOnInfill ") != 0 );
// Following value can be changed to only display reactions above a certain magnitude.
double dMinReactionForDisplay = _Map.getDouble("MinReactionForDisplay ");

// Only display reactions for non-infill truss type - Remove this code to write reaction for all pieces.
if ( ( dReactionMagnitude == 0 || dReactionMagnitude > dMinReactionForDisplay ) && nShowItem == TRUE  )
{
	// Lift the reference point alittle so it's more visible.
	Point3d ptRefPoint( _Pt0 - reactionVector * U( 200 ) +  vZ* U( vecZOffset + 5.0 ) );

	// Create a line with arrow to show the reaction vector.
	PLine lnReactionLine( ptRefPoint + reactionVector * U( 25 ), ptRefPoint + reactionVector * U( 100 ) );
	disp.draw( lnReactionLine );

	PLine lnArrow( ptRefPoint + reactionVector * U( 60 ) - trussNormalVector * U( 30 ), ptRefPoint + reactionVector * U( 100 ) );
	lnArrow.addVertex( ptRefPoint + reactionVector *U( 60 ) + trussNormalVector * U( 30 ) );
	disp.draw( lnArrow );

	// Create the formated reaction string to 3 decimal points.
	String strReactionMag;
	
	if ( nMetric == 1 )
	{
		strReactionMag.format( "%5.3fkN",dReactionMagnitude );
	}
	else
	{
		strReactionMag.format( "%5.3fpsf", dReactionMagnitude );
	}

	disp.textHeight( U(60) ); 
	disp.draw( strReactionMag,  ptRefPoint - reactionVector,  trussNormalVector, reactionVector * -1, 0 , 0 );
}









#End
#BeginThumbnail












#End
