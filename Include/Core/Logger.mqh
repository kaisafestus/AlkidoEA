#ifndef __LOGGER_MQH__
#define __LOGGER_MQH__

void LogInfo(string message)
{
   Print("[INFO] ",message);
}

void LogError(string message)
{
   Print("[ERROR] ",message);
}

#endif
