#Version 8
#BeginDescription
Select a number of Tsl's, set the property you want to change, then change it, if the value matches a certain value.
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
Unit(1,"mm");
double dEps = U(0.00001); // tolerance used in double comparison

if (_bOnInsert) {
	
	// first select all the Tsl's that you want to consider to change properties
	TslInst arTsl[0];
	PrEntity ssE(T("|Select the Tsls to investigate|"), TslInst());
	if (ssE.go()) {
		Entity ents[] = ssE.set();
		for (int e=0; e<ents.length(); e++) {
			TslInst tsl = (TslInst) ents[e];
			if (tsl.bIsValid())
				arTsl.append(tsl);
		}
		reportMessage (T("\n|Number of Tsls selected:| ") + arTsl.length());
	}
	
	// collect list of tsl names, and properties
	String arTslName[0];
	String arTslPropName[0];
	for (int t=0; t<arTsl.length(); t++) {
		TslInst tsl = arTsl[t];
		
		// collect the tsl name
		String strName = tsl.opmName();
		if (arTslName.find(strName)<0)
			arTslName.append(strName);

		String arPropName[] = tsl.getListOfPropNames();
		for (int p=0; p<arPropName.length(); p++) {
			String strPropName = arPropName[p];
			if (arTslPropName.find(strPropName)<0)
				arTslPropName.append(strPropName);
		}
	}
	
	String arTypes[] = {T("|Integer|"), T("|Double|"), T("|String|")};
	
	PropString pName(0,arTslName,T("|Select Tsl type|"));
	PropString pPropName(1,arTslPropName,T("|Select property|"));
	PropString pPropType(2,arTypes,T("|Select property type|"));
	PropString pPropOldValue(3,"",T("|Prop old value|"));
	PropString pPropNewValue(4,"",T("|Prop new value|"));
	showDialog();
	int nType = arTypes.find(pPropType,0); // nType = 0,1,2
	
	
	// now loop over the properties, and change the values that match
	int nNumValuesChanged = 0;
	for (int t=0; t<arTsl.length(); t++) {
		TslInst tsl = arTsl[t];
		
		// check the tsl name
		String strName = tsl.opmName();
		if (strName!=pName)
			continue; // jump to next t
			
		// check the property name and type
		if (nType==0 && tsl.hasPropInt(pPropName)) {
			int nOldVal = tsl.propInt(pPropName);
			if (nOldVal==pPropOldValue.atoi()) { // check if the value is the same
				tsl.setPropInt(pPropName,pPropNewValue.atoi());
				nNumValuesChanged ++;
			}
		}
		
		// check the property name and type
		else if (nType==1 && tsl.hasPropDouble(pPropName)) {
			double dOldVal = tsl.propDouble(pPropName);
			if (abs(dOldVal-pPropOldValue.atof())<dEps) { // check if the value is the same
				tsl.setPropDouble(pPropName,pPropNewValue.atof());
				nNumValuesChanged ++;
			}
		}

		// check the property name and type
		else if (nType==2 && tsl.hasPropString(pPropName)) {
			String strOldVal = tsl.propString(pPropName);
			if (strOldVal==pPropOldValue) { // check if the value is the same
				tsl.setPropString(pPropName,pPropNewValue);
				nNumValuesChanged ++;
			}
		}

	}
	
	reportMessage(T("\n|Number of properties changed:| ")+nNumValuesChanged);
	
	eraseInstance();
	return;
}
#End
#BeginThumbnail

#End
