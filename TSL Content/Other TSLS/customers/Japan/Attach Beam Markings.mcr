#Version 7
#BeginDescription
Modified by: Santiago Ramírez (sr@hsb-cad.com)
date:(01/March/2007) 
version 1.2 



Modified by: Santiago Ramírez (sr@hsb-cad.com)
date:(26/Feb/2007) 
version 1.1 



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
Unit(1,"mm");


String strYesNo[]= {T("Yes"), T("No")};
PropString strShow (0, strYesNo, T("Display Letters"),0);

Beam bmAllBm[0];
if( _bOnInsert )
{
	/*
	showDialogOnce();
	PrEntity ssE(T("Select a set of beams"),Beam());
	if( ssE.go() ) {
	_Beam = ssE.beamSet();
	}
	return;
	
	*/
	 showDialogOnce();
  //Select an element
  _Element.append(getElement(T("Select an element")));
  //Return to drawing. _bOnInsert is set to FALSE
  return;
}
String arHSBid[0];
	String arMinimiser[0];
	String arSubLabel[0];

	arHSBid.append("114");
	arMinimiser.append("S");
	arSubLabel.append("S");

	arHSBid.append("114");
	arMinimiser.append("S");
	arSubLabel.append("");

	arHSBid.append("117");
	arMinimiser.append("S");
	arSubLabel.append("");

	arHSBid.append("10002");
	arMinimiser.append("C");
	arSubLabel.append("");

	arHSBid.append("10003");
	arMinimiser.append("C");
	arSubLabel.append("");

	arHSBid.append("102");
	arMinimiser.append("C");
	arSubLabel.append("");

	arHSBid.append("105");
	arMinimiser.append("C");
	arSubLabel.append("");

	arHSBid.append("128");
	arMinimiser.append("C");
	arSubLabel.append("");

	arHSBid.append("130");
	arMinimiser.append("J");
	arSubLabel.append("");

	arHSBid.append("131");
	arMinimiser.append("K");
	arSubLabel.append("");

	arHSBid.append("133");
	arMinimiser.append("K");
	arSubLabel.append("");

	arHSBid.append("138");
	arMinimiser.append("K");
	arSubLabel.append("");

	arHSBid.append("139");
	arMinimiser.append("K");
	arSubLabel.append("");

	arHSBid.append("81");
	arMinimiser.append("K");
	arSubLabel.append("");

	arHSBid.append("82");
	arMinimiser.append("K");
	arSubLabel.append("");

	arHSBid.append("79");
	arMinimiser.append("J");
	arSubLabel.append("");

	arHSBid.append("80");
	arMinimiser.append("J");
	arSubLabel.append("");

	arHSBid.append("88");
	arMinimiser.append("C");
	arSubLabel.append("");

	arHSBid.append("89");
	arMinimiser.append("C");
	arSubLabel.append("");

	arHSBid.append("90");
	arMinimiser.append("C");
	arSubLabel.append("");

	arHSBid.append("95");
	arMinimiser.append("C");
	arSubLabel.append("");

	arHSBid.append("96");
	arMinimiser.append("C");
	arSubLabel.append("");

	arHSBid.append("97");
	arMinimiser.append("C");
	arSubLabel.append("");

	arHSBid.append("98");
	arMinimiser.append("C");
	arSubLabel.append("");

	arHSBid.append("99");
	arMinimiser.append("C");
	arSubLabel.append("");

	arHSBid.append("84");
	arMinimiser.append("C");
	arSubLabel.append("");

	arHSBid.append("85");
	arMinimiser.append("C");
	arSubLabel.append("");

	arHSBid.append("214");
	arMinimiser.append("K");
	arSubLabel.append("");

	arHSBid.append("18");
	arMinimiser.append("S");
	arSubLabel.append("");

	arHSBid.append("24");
	arMinimiser.append("S");
	arSubLabel.append("");

	arHSBid.append("25");
	arMinimiser.append("S");
	arSubLabel.append("");

	arHSBid.append("30");
	arMinimiser.append("S");
	arSubLabel.append("");

	arHSBid.append("31");
	arMinimiser.append("S");
	arSubLabel.append("");

	arHSBid.append("78000");
	arMinimiser.append("SS");
	arSubLabel.append("");

	arHSBid.append("26");
	arMinimiser.append("K");
	arSubLabel.append("");

	arHSBid.append("73");
	arMinimiser.append("J");
	arSubLabel.append("");

	arHSBid.append("74");
	arMinimiser.append("J");
	arSubLabel.append("");

	arHSBid.append("66");
	arMinimiser.append("C");
	arSubLabel.append("");

	arHSBid.append("67");
	arMinimiser.append("C");
	arSubLabel.append("");

	arHSBid.append("68");
	arMinimiser.append("C");
	arSubLabel.append("");

	arHSBid.append("69");
	arMinimiser.append("C");
	arSubLabel.append("");

	arHSBid.append("75");
	arMinimiser.append("K");
	arSubLabel.append("");

	arHSBid.append("76");
	arMinimiser.append("K");
	arSubLabel.append("");


if(_Element[0].bIsKindOf(Wall()))
{

	//Beam bmAllBm[0];
	bmAllBm.append(_Element[0].beam());
	//bmAllBm.append(_Beam);


	
	int xx=bmAllBm.length();
	for (int i =0; i<bmAllBm.length(); i++)
	{
		String StrType=T(bmAllBm[i].name("type"));
		if(StrType=="Header")
		{
			bmAllBm.removeAt(i);
			i--;
		}
	}


	//Parameters that are needed toclone the TSL
	TslInst tsl;
	String sScriptName;
	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
	Entity lstEnts[0];
	Beam lstBeams[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	/*
	if (nModel==0)
	{
		sScriptName = "SST BH Hanger Japan"; // name of the script
		lstPropDouble.append(dOffset);
		lstPropDouble.append(prDoMilling);
		lstPropString.append(strDisplay);
		lstPropString.append(strDisp);
	}else if (nModel==1)
	{
		sScriptName = "SST JH Hanger Japan"; // name of the script
		lstPropDouble.append(dOffset);
		lstPropString.append(strDisplay);
		lstPropString.append(strDisp);
	}else if (nModel==2)
	{
		sScriptName = "SST ITT Hanger Japan"; // name of the script
		lstPropDouble.append(dOffset);
		lstPropString.append(strDisplay);
		lstPropString.append(strDisp);
	}
	*/
	//AutoMatic insertion---------------------------
	//copy the list of selected entities,ssE, to a local array,ents 
	//turn the selectet set into an array of beams
	Beam ssBeams[0];	
	
	
	for (int i =0; i<bmAllBm.length(); i++)
	{
		Beam bm = (Beam)bmAllBm[i];
		if(_Element[0].vecZ().isPerpendicularTo(bm.vecX()))
			ssBeams.append(bm);
	}//for (int i =0; i<bmAllBm.length(); i++){

	if (ssBeams.length()<1) { eraseInstance(); return;}

	_Pt0=ssBeams[0].ptCen();

	//report the number of beams
	reportMessage ("\n number of beams selected: " + ssBeams.length());	
	Beam listFemaleBeams[0];		//Female beams
	Beam bmUsedFemale[0];
	for( int i = 0; i< ssBeams.length(); i++)
	{
		Body bdx=ssBeams[i].envelopeBody();
		bdx.vis(7);
		listFemaleBeams= ssBeams;	//*1* array of listBFemale is equal to array of ssBeams
		Beam bmNew;			//*2*bmNew is a beam
		listFemaleBeams[i] = bmNew;	//*3*one element i is set to invalid beam bmNew.

		listFemaleBeams = ssBeams[i].filterBeamsPerpendicular(listFemaleBeams); // *4*

		int bOverWriteExisting = TRUE;	//TRUE=>Overwrite,  FALSE=>Not Overwrite
		double dRange = U(10);		//ExtendDistanceAllowed
		listFemaleBeams = ssBeams[i].filterBeamsTConnection(listFemaleBeams, dRange, bOverWriteExisting);

		for( int b=0; b<listFemaleBeams.length(); b++)
		{
			//listFemaleBeams[b].setColor(2);
			// *1*      No instance if there is no conditions to fit
			Line lnFemale (listFemaleBeams[b].ptCen(), listFemaleBeams[b].vecX());
			Beam bmPosibleMale[0];
			Beam bmValids[0];//Male Beams	

			// *2*	both 2beams are valid for T connection	
			if (!(listFemaleBeams[b].hasTConnection (ssBeams[i], dRange, bOverWriteExisting)))
			{
				Vector3d vx= listFemaleBeams[b].vecX();
				if (bmUsedFemale.find(listFemaleBeams[b])!=-1)
					continue;
				bmUsedFemale.append(listFemaleBeams[b]);
				bmPosibleMale=listFemaleBeams[b].filterBeamsCapsuleIntersect(ssBeams);
				for (int k=0; k<bmPosibleMale.length(); k++)
				{
					if (bmPosibleMale[k].vecX().isPerpendicularTo(listFemaleBeams[b].vecX()))
					{
						if (bmPosibleMale[k].hasTConnection (listFemaleBeams[b], dRange, bOverWriteExisting))
						{
						//	if (abs(listFemaleBeams[b].vecX().dotProduct(listFemaleBeams[b].ptCen()-bmPosibleMale[k].ptCen()))<(listFemaleBeams[b].dL()*0.5)-bmPosibleMale[k].dD(listFemaleBeams[b].vecX()))
							{
								bmValids.append(bmPosibleMale[k]);
							}
						}
					}
				}
					
				Beam bmUsedMale[0];
			
				for (int m=0; m<bmValids.length(); m++)
				{
					Beam bmGroup[0];
					if (bmUsedMale.find(bmValids[m])!=-1)
						continue;
					bmGroup.append(bmValids[m]);
					bmUsedMale.append(bmValids[m]);
					//////////////////////////////////////
					
					int bFound=TRUE;
					
					for (int q=0; q<bmGroup.length(); q++)
					{
						for (int o=0; o<bmValids.length(); o++)
						{
							if (bmGroup[q]!=bmValids[o] && bmUsedMale.find(bmValids[o])==-1)
							{
								Line lnMale (bmGroup[q].ptCen(), bmGroup[q].vecX());
								Point3d ptIntersect = lnMale.closestPointTo(lnFemale);
							
								Vector3d vecX0=ptIntersect-bmGroup[q].ptCen();
								vecX0.normalize();	

								if (vecX0.dotProduct(listFemaleBeams[b].ptCen()-bmValids[o].ptCen())>=0)
								{
									int cc=abs(vx.dotProduct(bmGroup[q].ptCen()-bmValids[o].ptCen()));
									int vv=((bmGroup[q].dD(vx)+bmValids[o].dD(vx))*0.5)+Unit(.5,"mm");


							
									if (abs(vx.dotProduct(bmGroup[q].ptCen()-bmValids[o].ptCen()))<((bmGroup[q].dD(vx)+bmValids[o].dD(vx))*0.5)+Unit(.5,"mm"))
									{
										bmGroup.append(bmValids[o]);
										bmUsedMale.append(bmValids[o]);
										q--;
										break;
									}
								}
							}
						}
					}

					Body bdMale;
					Beam bmGroupSorted[]=listFemaleBeams[b].vecX().filterBeamsPerpendicularSort(bmGroup);
					Beam bmPosibleBloking[]=listFemaleBeams[b].filterBeamsCapsuleIntersect(ssBeams);

					for (int p=0; p<bmGroupSorted.length(); p++)
						bdMale.combine(bmGroupSorted[p].envelopeBody());

					Line lnMale (bdMale.ptCen(), bmGroupSorted[0].vecX());
					Point3d ptIntersect = lnMale.closestPointTo(lnFemale);
					//ptIntersect .vis(4);	

					Vector3d vecX0=ptIntersect-bdMale.ptCen();
					vecX0.normalize();
					vecX0.vis(_Pt0, 2);
					ptIntersect=ptIntersect-vecX0*listFemaleBeams[b].dD(vecX0);
					//ptIntersect.vis(1);
					_Pt0=ptIntersect;
					double bdW = bmGroupSorted[0].dD(listFemaleBeams[b].vecX())*bmGroupSorted.length()+U(100);
					Body bdHanger (ptIntersect, listFemaleBeams[b].vecX(), vecX0, _Element[0].vecZ(), U(bdW), U(100), U(100), 0, 0, 0);
					bdHanger.vis(2);
					int nInsert=TRUE;
					for (int m=0; m<bmPosibleBloking.length(); m++)
						if (bmGroupSorted.find(bmPosibleBloking[m])==-1 && listFemaleBeams[b]!=bmPosibleBloking[m])
							if (bdHanger.hasIntersection(bmPosibleBloking[m].envelopeBody()))//bmUsedMale.find(bmValids[m])!=-1
								nInsert=FALSE;
					
					lstBeams.setLength(0);
					if (nInsert)
						if (bmGroupSorted.length()>=1)
						{
							lstBeams.append(bmGroupSorted[0]);
							lstBeams.append(listFemaleBeams[b]);		

							if (bmGroup.length()>1)
								for (int p=1; p<bmGroup.length(); p++)
									lstBeams.append(bmGroupSorted[p]);
									
						}
						int dd=lstBeams.length();
						
						Beam bmMale[0];
						bmMale=lstBeams;
						bmMale.removeAt(1);
						
						int nIndividual;	

						if(bmMale.length()==1)
						{
							String strSubLabel = "";
							String strHSBid = bmMale[0].hsbId();
							int foundID = arHSBid.find(strHSBid );
							if (foundID>-1)
							{
								strSubLabel=arSubLabel[foundID];
							}

							bmMale[0].setSubLabel(strSubLabel);
						
							//Define points on both sides of the beam
 							Point3d ptBm1 = bmMale[0].ptCen() - 0.5 * bmMale[0].vecY() * bmMale[0].dW();
							Point3d ptBm2 = bmMale[0].ptCen() + 0.5 * bmMale[0].vecY() * bmMale[0].dW();
						//	ptBm1.vis(3);
						//	ptBm2 .vis(3);
							Body bd =bmMale[0].envelopeBody();
							bd.vis(3);
						
							//Define a line through those points in the vecX direction of this beam.
							Line lnBm1(ptBm1, bmMale[0].vecX());
							Line lnBm2(ptBm2, bmMale[0].vecX());	

							//Filter all beams with a T-connection on this beam. dRange is 0.
							Beam arBmT[0];
							arBmT.append(lstBeams[1]);	

							//get the angle of the beam on the positive side of the beam Add a ">" sign to it (this is the token).
							String sCutAngle =bmMale[0].strCutP() + ">";
							//filter the angle out of sCutAngle (0.00>30.00>). Get index 1 of the string use ">" as seperation sign.
							String sAngle = sCutAngle.token(0,">");
							//Convert angle to double
							double dAngle = sAngle.atof();
							sAngle = abs(dAngle);
							
							if(abs(dAngle)>.001){
						  		Point3d ptMark= bmMale[0].ptCen()+(0.5*bmMale[0].dL())*bmMale[0].vecX();
							  	Vector3d vecNormalFace = bmMale[0].vecY();
		
								if (dAngle>0){
								sAngle = "/"+sAngle;
								}
								else{
									sAngle = "\\"+sAngle;
								}
						    		Mark mark1( ptMark, vecNormalFace,sAngle );
								mark1.setTextPosition(0,-1,0);
						    		bmMale[0].addTool(mark1);
							}
							
							//get the angle of the beam on the positive side of the beam Add a ">" sign to it (this is the token).
  							String sCutAngleN =bmMale[0].strCutN() + ">";
							//filter the angle out of sCutAngle (0.00>30.00>). Get index 1 of the string use ">" as seperation sign.
							String sAngleN = sCutAngleN.token(0,">");
							//Convert angle to double
							double dAngleN = sAngleN.atof();
							sAngleN = abs(dAngleN);
							if(abs(dAngleN)>.001){
								Point3d ptMark= bmMale[0].ptCen()+(-0.5*bmMale[0].dL())*bmMale[0].vecX();
							  	Vector3d vecNormalFace = bmMale[0].vecY();
		
								if (dAngleN>0){
									sAngleN = "\\"+sAngleN;
								}
								else{
									sAngleN = "/"+sAngleN;
								}
							    	Mark mark1( ptMark, vecNormalFace,sAngleN );
								mark1.setTextPosition(0,1,0);
								
								bmMale[0].addTool(mark1);
							}
							//Loop over all beams with a T-connection with male beam.
 							for(int j=0; j<arBmT.length(); j++){
								arBmT[j].envelopeBody().vis(3);
								//Eliminate head-to-head beams.
						    		if( arBmT[j].hasTConnection(bmMale[0], 0.5 * bmMale[0].dW(), TRUE) ) continue;	

						    		//Vector in direction of centerpoint of male beam
						    		Vector3d vecNormalFace = arBmT[j].vecY();
						   	 	if( arBmT[j].vecY().dotProduct(bmMale[0].ptCen() - arBmT[j].ptCen()) < 0 ){
						  	    		vecNormalFace = -arBmT[j].vecY();
    						    		}
						 		//Point for plane to find intersection with lines.
						    		Point3d ptMarkPlane = arBmT[j].ptCen() + 0.5 * vecNormalFace * arBmT[j].dW();	

						   		//Define points on beam with a T-connection
		                   	      	//Find intersection points with lines and a plane
						    		if (abs(lnBm1.vecX().dotProduct(arBmT[j].vecY()))<0.01) continue;
						    		if (abs(lnBm2.vecX().dotProduct(arBmT[j].vecY()))<0.01) continue;
						   		Point3d ptMark1 = lnBm1.intersect(Plane(ptMarkPlane, arBmT[j].vecY()),0);
						    		Point3d ptMark2 = lnBm2.intersect(Plane(ptMarkPlane, arBmT[j].vecY()),0);
						   		ptMark1.vis();
						    		ptMark2.vis();
						
								String strMark = bmMale[0].hsbId();
								int foundID = arHSBid.find(strMark);
								if (foundID>-1){
								strMark=arMinimiser[foundID];
								}
								//-------RH (2007-01-31)
								//Mark mark;
								if(strShow ==T("Yes"))
								{
						  			Mark mark( ptMark1, ptMark2, vecNormalFace,strMark);
									//Add tool to the female beam of the T-connection.
						   			 arBmT[j].addTool(mark);
								}
								else
								{
									Mark mark( ptMark1, ptMark2, vecNormalFace,"");
									//Add tool to the female beam of the T-connection.
						    			arBmT[j].addTool(mark);
								}
							}
						}
						
						else  
						{
							Point3d ptMin;
							Point3d ptMax;
							int nCh=0;	

							for(int m=0;m<bmMale.length()-1;m++)
							{
								//int nCh=0;
								String strMarkL= bmMale[m].hsbId();
								int foundIDL = arHSBid.find(strMarkL);
								if (foundIDL>-1){
									strMarkL=arMinimiser[foundIDL];
								}
							
								ptMax=bmMale[m].ptCen() - 0.5 * bmMale[m].vecY() * bmMale[m].dW();
								ptMin= bmMale[m].ptCen() + 0.5 * bmMale[m].vecY() * bmMale[m].dW();
							
								ptMin.vis(4);
								//ptMax.vis(3);
													
								String strMarkR= bmMale[m+1].hsbId();
								int foundIDR = arHSBid.find(strMarkR);
								if (foundIDR>-1){
									strMarkR=arMinimiser[foundIDR];
								}
							
								if(strMarkL==strMarkR)
								{
									ptMax=bmMale[m+1].ptCen() - 0.5 * bmMale[m+1].vecY() * bmMale[m+1].dW();	
									ptMax.vis(3);
									continue;						
								}
															
								else
								{
									
									nCh=1;
									//for the left side
									Line lnBm1(ptMin, bmMale[0].vecX());
									Line lnBm2(ptMax, bmMale[0].vecX());
									
									Vector3d vecNormalFace = lstBeams[1].vecY();
							   	 	if( lstBeams[1].vecY().dotProduct(bmMale[0].ptCen() - lstBeams[1].ptCen()) < 0 ){
							  	    		vecNormalFace = -lstBeams[1].vecY();
    							    		}
							 		//Point for plane to find intersection with lines.
							    		Point3d ptMarkPlane = lstBeams[1].ptCen() + 0.5 * vecNormalFace * lstBeams[1].dW();		

							
									if (abs(lnBm1.vecX().dotProduct(lstBeams[1].vecY()))<0.01) continue;
							    		if (abs(lnBm2.vecX().dotProduct(lstBeams[1].vecY()))<0.01) continue;
							   		Point3d ptMark1 = lnBm1.intersect(Plane(ptMarkPlane, lstBeams[1].vecY()),0);
							    		Point3d ptMark2 = lnBm2.intersect(Plane(ptMarkPlane, lstBeams[1].vecY()),0);
							   		ptMark1.vis();
							    		ptMark2.vis();
								
						
									//-------RH (2007-01-31)
									//Mark mark;
									if(strShow ==T("Yes"))
									{
						  				Mark mark( ptMark1, ptMark2, vecNormalFace,strMarkL);
										//Add tool to the female beam of the T-connection.
						   				  lstBeams[1].addTool(mark);
									}
									else
									{
										Mark mark( ptMark1, ptMark2, vecNormalFace,"");
										//Add tool to the female beam of the T-connection.
							    			 lstBeams[1].addTool(mark);
									}
									
									if(bmMale.length()>2)
									{
										continue;
									}
									else
									{	
										//right side
									
										ptMax=bmMale[1].ptCen() - 0.5 * bmMale[1].vecY() * bmMale[1].dW();
										ptMin= bmMale[1].ptCen() + 0.5 * bmMale[1].vecY() * bmMale[1].dW();
		
										Line lnBm1(ptMin, bmMale[0].vecX());
										Line lnBm2(ptMax, bmMale[0].vecX());
								
										Vector3d vecNormalFace = lstBeams[1].vecY();
							   	 		if( lstBeams[1].vecY().dotProduct(bmMale[0].ptCen() - lstBeams[1].ptCen()) < 0 ){
							  	    			vecNormalFace = -lstBeams[1].vecY();
    							    			}
							 			//Point for plane to find intersection with lines.
							    			Point3d ptMarkPlane = lstBeams[1].ptCen() + 0.5 * vecNormalFace * lstBeams[1].dW();	

							
										if (abs(lnBm1.vecX().dotProduct(lstBeams[1].vecY()))<0.01) continue;
								    		if (abs(lnBm2.vecX().dotProduct(lstBeams[1].vecY()))<0.01) continue;
								   		Point3d ptMark1 = lnBm1.intersect(Plane(ptMarkPlane, lstBeams[1].vecY()),0);
								    		Point3d ptMark2 = lnBm2.intersect(Plane(ptMarkPlane, lstBeams[1].vecY()),0);
								   		ptMark1.vis();
								    		ptMark2.vis();
							
						
										//-------RH (2007-01-31)
										//Mark mark;
										if(strShow ==T("Yes"))
										{
								  			Mark mark( ptMark1, ptMark2, vecNormalFace,strMarkR);
											//Add tool to the female beam of the T-connection.
								   			  lstBeams[1].addTool(mark);
										}
										else
										{
											Mark mark( ptMark1, ptMark2, vecNormalFace,"");
											//Add tool to the female beam of the T-connection.
								    			 lstBeams[1].addTool(mark);
										}	
									}		
								}		
							}
					
							if(nCh==0)
							{
								ptMin= bmMale[0].ptCen() + 0.5 * bmMale[0].vecY() * bmMale[0].dW();
								Line lnBm1(ptMin, bmMale[0].vecX());
								Line lnBm2(ptMax, bmMale[bmMale.length()-1].vecX());
							
								Vector3d vecNormalFace = lstBeams[1].vecY();
						   		if( lstBeams[1].vecY().dotProduct(bmMale[0].ptCen() - lstBeams[1].ptCen()) < 0 ){
						  	  		vecNormalFace = -lstBeams[1].vecY();
    						    		}
						 		//Point for plane to find intersection with lines.
							    	Point3d ptMarkPlane = lstBeams[1].ptCen() + 0.5 * vecNormalFace * lstBeams[1].dW();	

							
								if (abs(lnBm1.vecX().dotProduct(lstBeams[1].vecY()))<0.01) continue;
							    	if (abs(lnBm2.vecX().dotProduct(lstBeams[1].vecY()))<0.01) continue;
							   	Point3d ptMark1 = lnBm1.intersect(Plane(ptMarkPlane, lstBeams[1].vecY()),0);
							    	Point3d ptMark2 = lnBm2.intersect(Plane(ptMarkPlane, lstBeams[1].vecY()),0);
							   	ptMark1.vis();
							    	ptMark2.vis();
						
								String strMark = bmMale[0].hsbId();
								int foundID = arHSBid.find(strMark);
								if (foundID>-1){
									strMark=arMinimiser[foundID];
								}
					
							
								//-------RH (2007-01-31)
								//Mark mark;
								if(strShow ==T("Yes"))
								{
							  		Mark mark( ptMark1, ptMark2, vecNormalFace,strMark );
									//Add tool to the female beam of the T-connection.
							   		  lstBeams[1].addTool(mark);
								}
								else
								{
									Mark mark( ptMark1, ptMark2, vecNormalFace,"");
									//Add tool to the female beam of the T-connection.
							    		 lstBeams[1].addTool(mark);
								}
							}
						}					
				}
			}
		}
	}
}

else
{
	//Assign selected element to el.
	Element el = _Element[0];
	//Create coordsys.
	CoordSys csEl = el.coordSys();

	//Get all beams from this element.
	Beam arBm[] = el.beam();
	
	for(int i=0; i<arBm.length(); i++)
	{

		String strSubLabel = "";
		String strHSBid = arBm[i].hsbId();
		int foundID = arHSBid.find(strHSBid );
		if (foundID>-1){
			strSubLabel=arSubLabel[foundID];
		}

		arBm[i].setSubLabel(strSubLabel);

	
		//Define points on both sides of the beam
		Point3d ptBm1 = arBm[i].ptCen() - 0.5 * arBm[i].vecY() * arBm[i].dW();
 		Point3d ptBm2=arBm[i].ptCen() + 0.5 * arBm[i].vecY() * arBm[i].dW();
		//ptBm1.vis(3);
	//	ptBm2 .vis(3);
		Body bd =arBm[i].envelopeBody();
		//bd.vis(3);
	
		//Define a line through those points in the vecX direction of this beam.
  		Line lnBm1(ptBm1, arBm[i].vecX());
  		Line lnBm2(ptBm2, arBm[i].vecX());

		//Filter all beams with a T-connection on this beam. dRange is 0.
		Beam arBmT[] = arBm[i].filterBeamsTConnection(arBm, 0.5 * arBm[i].dW(), TRUE);
		//get the angle of the beam on the positive side of the beam Add a ">" sign to it (this is the token).
		String sCutAngle =arBm[i].strCutP() + ">";
		//filter the angle out of sCutAngle (0.00>30.00>). Get index 1 of the string use ">" as seperation sign.
		String sAngle = sCutAngle.token(0,">");
		//Convert angle to double
		double dAngle = sAngle.atof();
		sAngle = abs(dAngle);

		if(abs(dAngle)>.001){
		  	Point3d ptMark= arBm[i].ptCen()+(0.5*arBm[i].dL())*arBm[i].vecX();
  			Vector3d vecNormalFace = arBm[i].vecY();
	
			if (dAngle>0){
				sAngle = "/"+sAngle;
			}
			else{
				sAngle = "\\"+sAngle;
			}
		    	Mark mark1( ptMark, vecNormalFace,sAngle );
			mark1.setTextPosition(0,-1,0);
    			arBm[i].addTool(mark1);
  		}
		//get the angle of the beam on the positive side of the beam Add a ">" sign to it (this is the token).
		String sCutAngleN =arBm[i].strCutN() + ">";
		//filter the angle out of sCutAngle (0.00>30.00>). Get index 1 of the string use ">" as seperation sign.
		String sAngleN = sCutAngleN.token(0,">");
		//Convert angle to double
		double dAngleN = sAngleN.atof();
		sAngleN = abs(dAngleN);
		if(abs(dAngleN)>.001){
			Point3d ptMark= arBm[i].ptCen()+(-0.5*arBm[i].dL())*arBm[i].vecX();
		  	Vector3d vecNormalFace = arBm[i].vecY();
	
			if (dAngleN>0){
				sAngleN = "\\"+sAngleN;
			}
			else{
				sAngleN = "/"+sAngleN;
			}
		    	Mark mark1( ptMark, vecNormalFace,sAngleN );
			mark1.setTextPosition(0,1,0);

		    	arBm[i].addTool(mark1);
		  }
		  //Loop over all beams with a T-connection with male beam.
		  for(int j=0; j<arBmT.length(); j++){
			//arBmT[j].envelopeBody().vis(3);
		    	//Eliminate head-to-head beams.
		    	if( arBmT[j].hasTConnection(arBm[i], 0.5 * arBm[i].dW(), TRUE) ) continue;

		    	//Vector in direction of centerpoint of male beam
		    	Vector3d vecNormalFace = arBmT[j].vecY();
		    	if( arBmT[j].vecY().dotProduct(arBm[i].ptCen() - arBmT[j].ptCen()) < 0 ){
		     	 vecNormalFace = -arBmT[j].vecY();
		    	}
		    	//Point for plane to find intersection with lines.
		    	Point3d ptMarkPlane = arBmT[j].ptCen() + 0.5 * vecNormalFace * arBmT[j].dW();

		    	//Define points on beam with a T-connection
		    	//Find intersection points with lines and a plane
		    	if (abs(lnBm1.vecX().dotProduct(arBmT[j].vecY()))<0.01) continue;
		    	if (abs(lnBm2.vecX().dotProduct(arBmT[j].vecY()))<0.01) continue;
		    	Point3d ptMark1 = lnBm1.intersect(Plane(ptMarkPlane, arBmT[j].vecY()),0);
		    	Point3d ptMark2 = lnBm2.intersect(Plane(ptMarkPlane, arBmT[j].vecY()),0);
		    //	ptMark1.vis();
		  //  	ptMark2.vis();
		    	//Define a Mark-tool which draws two lines on the female beam of the T-connection.

		 	String strMark = arBm[i].hsbId();
		    	int foundID = arHSBid.find(strMark);
		    	if (foundID>-1){
       	    		strMark=arMinimiser[foundID];
		    	}
		   	//-------RH (2007-01-31)
			//Mark mark;
			if(strShow ==T("Yes"))
			{
		  		Mark mark( ptMark1, ptMark2, vecNormalFace,strMark);
				//Add tool to the female beam of the T-connection.
		   		 arBmT[j].addTool(mark);
			}
			else
			{
				Mark mark( ptMark1, ptMark2, vecNormalFace,"");
				//Add tool to the female beam of the T-connection.
		    		arBmT[j].addTool(mark);
			}
		}
		
  	}
}


Display disp(-1);	
PLine plDisp;
plDisp.addVertex(_Element[0].ptOrg());
plDisp.addVertex(_Element[0].ptOrg()+_Element[0].vecY()*U(20));
plDisp.addVertex(_Element[0].ptOrg()-_Element[0].vecY()*U(20));
plDisp.addVertex(_Element[0].ptOrg());
plDisp.addVertex(_Element[0].ptOrg()+_Element[0].vecX()*U(20));
plDisp.addVertex(_Element[0].ptOrg()-_Element[0].vecX()*U(20));
disp.draw(plDisp);




#End
#BeginThumbnail


#End
