#!/bin/bash

echo "Current branch name: "
echo $BITBUCKET_BRANCH
echo "Target branch name: "
echo $BITBUCKET_PR_DESTINATION_BRANCH

export INSTANCE_URL=https://test.salesforce.com;
export USE_DYNAMIC_CREDENTIALS=true;
echo "LAST_BRANCH ${LAST_BRANCH}"


if [[ $BITBUCKET_BRANCH == *"devRelease/v"* ]]; then
  echo "Current dev release credentials selected."
  prefix="devRelease/v";
  VER_FROM_BRANCH=${BITBUCKET_BRANCH#$prefix};
  V_UNDERSCORE=${VER_FROM_BRANCH//[\\.]/_};
  V_SPACE=${VER_FROM_BRANCH//[\\.]/};
  export USERNAME="RELEASE_${V_UNDERSCORE}_USER";
  export PASSWORD="RELEASE_${V_UNDERSCORE}_PASSWORD";
  export PORTALURL="RELEASE_${V_UNDERSCORE}_PORTAL_URL";
  export CLIENT_ID="RELEASE_${V_UNDERSCORE}_CLIENT_ID";
  export CUSTOM_DOMAIN_URL="RELEASE_${V_UNDERSCORE}_CUSTOM_DOMAIN_URL";
  export ACCESS_TOKEN="RELEASE_${V_UNDERSCORE}_ACCESS_TOKEN";
  export SFDX_TAG="v${V_SPACE}";
  export USED_KEY=$SERVER_KEY;

  URL_VARIABLE="RELEASE_${V_UNDERSCORE}_CUSTOM_DOMAIN_URL";
  URL_VARIABLE_VALUE="${!URL_VARIABLE}"
  if [ -n "$URL_VARIABLE_VALUE" ]; then
    export INSTANCE_URL=${URL_VARIABLE_VALUE}
  else
    export INSTANCE_URL=https://test.salesforce.com;
  fi
elif [[ $BITBUCKET_PR_DESTINATION_BRANCH == "sit" || $BITBUCKET_BRANCH == "sit" ]]; then
  echo "Current sit release credentials selected."
  export USERNAME="BSS_SIT_USER";
  export PASSWORD="BSS_SIT_PASSWORD";
  export PORTALURL="BSS_SIT_PORTAL_URL";
  export CLIENT_ID="BSS_SIT_CLIENT_ID";
  export ACCESS_TOKEN="BSS_SIT_ACCESS_TOKEN";
  export SFDX_TAG="sit";
  export INSTANCE_URL=https://test.salesforce.com;
  export CURRENT_REL_BRANCH="sit";
  export USED_KEY=$NEW_SERVER_KEY;

elif [[ $BITBUCKET_PR_DESTINATION_BRANCH == "fachowce" || $BITBUCKET_BRANCH == "fachowce" ]]; then
  echo "Current sit release credentials selected."
  export USERNAME="BSS_FACH_USER";
  export PASSWORD="BSS_FACH_PASSWORD";
  export PORTALURL="BSS_SIT_PORTAL_URL";
  export CLIENT_ID="BSS_FACHOWCE_CLIENT_ID";
  export ACCESS_TOKEN="BSS_SIT_ACCESS_TOKEN";
  export SFDX_TAG="fachowce";
  export INSTANCE_URL=https://test.salesforce.com;
  export CURRENT_REL_BRANCH="fachowce";
  export USED_KEY=$NEW_SERVER_KEY;
elif [[ $BITBUCKET_PR_DESTINATION_BRANCH == "preproduction" || $BITBUCKET_BRANCH == "preproduction" ]]; then
  echo "Current preproduction credentials selected."
  export USERNAME="BSS_PREPROD_USER";
  export PASSWORD="BSS_PREPROD_PASSWORD";
  export PORTALURL="BSS_PREPROD_PORTAL_URL";
  export CLIENT_ID="BSS_PREPROD_CLIENT_ID";
  export ACCESS_TOKEN="BSS_PREPROD_ACCESS_TOKEN";
  export SFDX_TAG="preproduction";
  export INSTANCE_URL=https://test.salesforce.com;
  export CURRENT_REL_BRANCH="preproduction";
  export USED_KEY=$SERVER_KEY;
else
  echo "No branch dependent credentials selected."
  V_UNDERSCORE=${CURRENT_VERSION//[\\.]/_}
  V_SPACE=${CURRENT_VERSION//[\\.]/}
  export USERNAME="RELEASE_${V_UNDERSCORE}_USER";
  export PASSWORD="RELEASE_${V_UNDERSCORE}_PASSWORD";
  export PORTALURL="RELEASE_${V_UNDERSCORE}_PORTAL_URL";
  export CLIENT_ID="RELEASE_${V_UNDERSCORE}_CLIENT_ID";
  export CUSTOM_DOMAIN_URL="RELEASE_${V_UNDERSCORE}_CUSTOM_DOMAIN_URL";
  export ACCESS_TOKEN="RELEASE_${V_UNDERSCORE}_ACCESS_TOKEN";
  export SFDX_TAG="v${V_SPACE}";
  export USED_KEY=$SERVER_KEY;

  URL_VARIABLE="RELEASE_${V_UNDERSCORE}_CUSTOM_DOMAIN_URL";
  URL_VARIABLE_VALUE="${!URL_VARIABLE}"
  if [ -n "$URL_VARIABLE_VALUE" ]; then
    export INSTANCE_URL=${URL_VARIABLE_VALUE}
  else
    export INSTANCE_URL=https://test.salesforce.com;
  fi
fi

echo "Selected username: "
echo $USERNAME

echo "Selected tag: "
echo $SFDX_TAG

if [ -z $CURRENT_REL_BRANCH ] ; then
  export CURRENT_REL_BRANCH="devRelease/v${CURRENT_VERSION}"
fi

echo "===== TRACE ====="
echo "USERNAME=$USERNAME"
echo "CLIENT_ID=$CLIENT_ID"
echo "SFDX_TAG=$SFDX_TAG"
echo "CURRENT_REL_BRANCH=$CURRENT_REL_BRANCH"
echo "USED_KEY=$USED_KEY"
echo "USERNAME value (\${!USERNAME})=${!USERNAME}"