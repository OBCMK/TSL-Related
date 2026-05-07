#Version 8
#BeginDescription
Version 1.7:RL:Jan 26 2010: Added some flags to keep it's execution to a minimum
Version 1.6 Removed reportWarning (cotton mouth time is over)
Version 1.5 Montreal kicked Cumbaya's ass 5 nothing ;-)
Version 1.4 Improved Functionality and added context menu commands
Version 1.3 Visible in Stud Layout Point display rep
Verison 1.2 Cumbaya is way better than Montreal.  If Cumbaya had a Hockey team they would beat Montreal 4 games to 0.    
Verison 1.1 It is now on steroids!!











#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 7
#KeyWords 
#BeginContents

PropInt nDistribution(0, 1, T("Distribution number"));


if( _bOnInsert ){
	if(insertCycleCount()>1)eraseInstance();
	
	PrEntity ssE(T("Select a set of elements"), ElementWallSF());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	
	_Pt0 = getPoint(T("Select a point for the distribution of the studs"));
	
	int n=getInt("Zone to Distribute [1/2/3/4/5/6/7/8/9/10]");
	nDistribution.set(n);

	//return;
}



String strContextAdd="Add Elements",strContextReselect="Re-Select Elements";

addRecalcTrigger(_kContext,strContextAdd);
addRecalcTrigger(_kContext,strContextReselect);

if(_kExecuteKey==strContextAdd)
{
	PrEntity ssE(T("Select a set of elements"), ElementWallSF());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
}


if(_kExecuteKey==strContextReselect)
{
	assignToLayer("0");
	_Element.setLength(0);
	
	PrEntity ssE(T("Select a set of elements"), ElementWallSF());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
}

if( _Element.length() == 0 ){eraseInstance(); return;}



//See if it has a proper display rep available
//Panel Layout
//showInDispRep(String strDispRepName); 
String arDReps[0];
arDReps.append(_ThisInst.dispRepNames() );

String strDRep="Model";
if(arDReps.find("Stud Layout Point")>-1)	strDRep="Stud Layout Point";

//else 	reportMessage("\nYou should create **Stud Layout Point** Display for the O-Type TSL's. Layout point will be visible in **Model**");







double dSymbolSize = U(1000, 12);
Display dp(-1);
dp.showInDispRep(strDRep);
dp.textHeight(.25*dSymbolSize);
Point3d ptXLeft = _Pt0 - _XW * .5 * dSymbolSize;
Point3d ptXRight = _Pt0 + _XW * .5 * dSymbolSize;
Point3d ptYLeft = _Pt0 - _YW * .5 * dSymbolSize;
Point3d ptYRight = _Pt0 + _YW * .5 * dSymbolSize;
PLine plSymbolX(ptXLeft, ptXRight);
PLine plArrowXLeft(ptXLeft + (_XW - _YW)* .07 * dSymbolSize, ptXLeft + (_XW + _YW)* .07 * dSymbolSize, ptXLeft - _XW * .07 * dSymbolSize, ptXLeft + (_XW - _YW)* .07 * dSymbolSize);
PLine plArrowXRight(ptXRight - (_XW - _YW)* .07 * dSymbolSize, ptXRight - (_XW + _YW)* .07 * dSymbolSize, ptXRight + _XW * .07 * dSymbolSize, ptXRight - (_XW - _YW)* .07 * dSymbolSize);
PLine plSymbolY(ptYLeft, ptYRight);
PLine plArrowYLeft(ptYLeft + (_YW - _XW)* .07 * dSymbolSize, ptYLeft + (_YW + _XW)* .07 * dSymbolSize, ptYLeft - _YW * .07 * dSymbolSize, ptYLeft + (_YW - _XW)* .07 * dSymbolSize);
PLine plArrowYRight(ptYRight - (_YW - _XW)* .07 * dSymbolSize, ptYRight - (_YW + _XW)* .07 * dSymbolSize, ptYRight + _YW * .07 * dSymbolSize, ptYRight - (_YW - _XW)* .07 * dSymbolSize);

dp.draw(plSymbolX);
dp.draw(plArrowXLeft);
dp.draw(plArrowXRight);
dp.draw(plSymbolY);
dp.draw(plArrowYLeft);
dp.draw(plArrowYRight);
dp.draw(nDistribution, _Pt0 + (.75*_XW+_YW) * .25 * dSymbolSize, _XW, _YW, 0, 0);

Map extDataMap;
extDataMap.setString("ITEM", "HSB-DISTRIBUTION");
extDataMap.setString("NR", nDistribution);
extDataMap.setString("X",_Pt0.X());
extDataMap.setString("Y", _Pt0.Y());
Map itemMap;
itemMap.setMap("EXTDATA", extDataMap);

//create a list of last changed props to trigger portion below
String arLastChanged[]={"Distribution number","_Pt0"};

if(_bOnElementDeleted){

	for( int e=0;e<_Element.length();e++ )
	{
		assignToElementFloorGroup(_Element[e], 0, 0, 'E'); // ADD THIS LINE
	
		dxaExportObject("ITEM", itemMap, _Element[e], TRUE); 
	 
		if(_Element[e].bIsKindOf(ElementWallSF()) )
		{
			ElementWallSF elWSF=(ElementWallSF) _Element[e];
			elWSF.setDistributionZone(nDistribution);
		}
		else if(_Element[e].bIsKindOf(ElementRoof()) )
		{
			ElementRoof elR=(ElementRoof) _Element[e];
			elR.setBeamDistribution("#"+ nDistribution);
		}
	}
}
if(_bOnInsert || _bOnDbCreated){	
	TslInst arAllTslsToCheck[0];
	String arElNames[0];
	
	for( int e=0;e<_Element.length();e++ )
	{		
		arElNames.append(_Element[e].number());
		TslInst arTsl[]=_Element[e].tslInstAttached();
			
		for( int t=arTsl.length()-1;t>-1;t-- )
		{
			if(arTsl[t].scriptName() == scriptName() && arTsl[t].handle()!= _ThisInst.handle())
			{
				arAllTslsToCheck.append(arTsl[t]);
			}
		}
	}


	for( int i=0;i<arAllTslsToCheck.length();i++ )
	{	

		TslInst tsl=arAllTslsToCheck[i];
		
		Entity ents[]=tsl.entity();
				
		//Element arEl[0];
		for( int f=ents.length()-1;f>-1;f--){
			if(!ents[f].bIsKindOf(Element())){
				ents.removeAt(f);
				continue;
			}
			Element el=(Element)ents[f];
				
			if(arElNames.find(el.number())>-1)ents.removeAt(f);
		}
						
		Point3d ptInsert=tsl.ptOrg();
		int nTSLZone=tsl.propInt(0);
				
				
		// bOnInsert
		if (_bOnInsert){
			reportMessage("\nCreating a new " + scriptName() + " TSL due to overlap on a common Element");
					
			tsl.dbErase();
					
			TslInst tslNew;
			String sScriptName = scriptName();
				
			Vector3d vecUcsX = _XW;
			Vector3d vecUcsY = _YW;
			Beam lstBeams[0];
			Entity lstEnts[0];
			lstEnts.append(ents);
			Point3d lstPoints[1];
			lstPoints[0]=ptInsert;
			int lstPropInt[1];
			lstPropInt[0]=nTSLZone;
			double lstPropDouble[0];
			String lstPropString[0];
						
			if(ents.length()>0)tslNew.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,lstPropInt, lstPropDouble,lstPropString );
					
			return;	
					
		}//END if (_bOnInsert)
	}
}








#End
#BeginThumbnail













#End
