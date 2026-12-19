local GetInfo = getinfo or debug.getinfo;
local Hooked = { };

local Detected, Kill;

setthreadidentity( 2 );

-- Hooks
do
	-- Adonis
	do
		for _, Value in getgc( true ) do
			if ( typeof( Value ) == "table" ) then
				local DetectedValue = rawget( Value, "Detected" );
				local KillValue = rawget( Value, "Kill" );

				if ( typeof( DetectedValue ) == "function" ) and ( not Detected ) then
					Detected = DetectedValue;

					local __Detected = nil; __Detected = hookfunction( Detected, function( )
						return true;
					end );

					table.insert( Hooked, Detected );
				end

				if ( rawget( Value, "Variables" ) ) and ( rawget( Value, "Process" ) ) and ( typeof( KillValue ) == "function" ) and ( not Kill ) then
					Kill = KillValue;

					local __Kill = nil; __Kill = hookfunction( Kill, function( ) end );

					table.insert( Hooked, Kill );
				end
			end
		end
	end

	-- Debug
	do
		local __Info = nil; __Info = hookfunction( getrenv( ).debug.info, newcclosure( function( ... )
			local Function, Mode = ...;

			if ( Detected ) and ( Function == Detected ) then
				return coroutine.yield( coroutine.running( ) );
			end

			return __Info( ... );
		end ) );
	end
end

setthreadidentity( 7 );
