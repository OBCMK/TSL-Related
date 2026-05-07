#Version 8
#BeginDescription
Version 1.5 Will make all walls . 144 to Field
Version 1.4 Will not recalc on dwg in
Verison 1.3 Work Around added for Wall Copy Bug
1.2 fixed issue with the 127 studs.  now will be randek
1.1 only 5 std wall hts else return short
Verison 1.0 Will not do anything if wall has been changed to T-Ply
patrick revision = changed 8'-11 5/8 to be the minimum wall ht for randek.  
patrick revision = changed field to 127.125 from 127.0625
roups walls by height & angle of top to be Short, Odd, or Field
Any Vertex over 10' 7-1/16" == "field"
Raked and under 10' 7-1/16" == "odd"
Not Raked and under 7' 11-5/8" == "short"
Not Raked and between test heights == <blank>













#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 5
#KeyWords 
#BeginContents
/*
<>--<>--<>--<>--<>--<>--<>--<>____ Craig Colomb _____<>--<>--<>--<>--<>--<>--<>--<>

-------Groups walls by height & angle of top to be Short, Odd, or Field

Any Vertex over 10' 7-1/16" == "field"
Raked and under 10' 7-1/16" == "odd"
Not Raked and under 7' 11-5/8" == "short"
Not Raked and between test heights == <blank>


V0.0 _ 11DEC2007__Version Description

                                                                                     cc@hsb-cad.com
<>--<>--<>--<>--<>--<>--<>--<>_____  craigcad.us  _____<>--<>--<>--<>--<>--<>--<>--<>
*/
Unit(1, "inch" ) ;
Display dp(-1) ;
dp.textHeight( U(2) ) ;

if(_bOnInsert){

	Element el= getElement(T("Select wall"));
	if(el.bIsKindOf(Wall())){
		_Element.append(el);
	}		
	return;
	
}//END _bOnInsert


Element el=_Element0;

if (! el.bIsValid() ) {
	reportMessage( T("\nWall not Valid HSB Wall") ) ;
	eraseInstance();
}

//__Prevent more than one instance generated
TslInst tslElAll[] = el.tslInstAttached();
for ( int i = 0; i < tslElAll.length(); i++){
	if(tslElAll[i].bIsValid())
	{
		if ( tslElAll[i].scriptName() == _ThisInst.scriptName() && tslElAll[i].handle() != _ThisInst.handle() )
		{
			Element elTsl=tslElAll[i].element();
			String strEl;
			
			if(elTsl.bIsValid())strEl=elTsl.number();
			
			if(strEl==el.number()){
				eraseInstance();
				return;
			}
		}
		
		else if ( tslElAll[i].scriptName()=="TIS_DET_SHEATHING"){
			String strShRule= tslElAll[i].propString("Splitting Rule"); 
			if(strShRule=="T-PLY")return;	
		}
	}
}


setDependencyOnEntity(el);

CoordSys csEl=el.coordSys();
Vector3d vX=csEl.vecX();
Vector3d vY=csEl.vecY();
Vector3d vZ=csEl.vecZ();
_Pt0=csEl.ptOrg();

//dp.draw(_ThisInst.scriptName(),_Pt0,  vX, vY , 1, 1, _kModel);	

double dWallHeight ;
PLine plWall = el.plEnvelope() ;
Point3d ptVertices[] = plWall.vertexPoints(0 ) ;
Line lnUp ( _Pt0, vY ) ;
Point3d ptSorted[] = lnUp.projectPoints( ptVertices ) ;
ptSorted = lnUp.orderPoints( ptSorted ) ;
int iSortedLength = ptSorted.length() ;
reportMessage( iSortedLength ) ;
if(ptSorted.length()==0)return;

//__Last point of sorted array should be top of wall
dWallHeight = ptSorted[  iSortedLength - 1 ].Z() - ptSorted[0].Z() ;
	
 //__This routine is likely redundant,
//__ added to double-check runtime error on hsb_recalc of wall
if (! el.bIsValid() ) {
	reportMessage( T("\nWall not Valid HSB Wall") ) ;
	eraseInstance();
	return;
}

if ( dWallHeight > U(144) ) {	
	el.setSubType( "FIELD BUILT" ) ;
	eraseInstance();
	return;
}


double arDblsRandek[]={U(95.625),U(107.625),U(115.0625),U(119.625),U(127.0625)};
for ( int i = 0; i < arDblsRandek.length(); i++){
if(abs(dWallHeight-arDblsRandek[i])<U(0.09))
{
el.setSubType( "RANDEK" ) ;
eraseInstance();
return;
}
}

//__If none of the above instances are found default is nothing
el.setSubType( "SHORT" ) ;
eraseInstance();





















#End
#BeginThumbnail














#End
