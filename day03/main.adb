with Ada.Text_IO; use Ada.Text_IO;
with Ada.Containers.Indefinite_Vectors;

procedure Main is
   Input : File_Type;
   Input_Name : constant String := "input";

   package String_Vectors is
      new Ada.Containers.Indefinite_Vectors
         (Index_Type => Positive,
         Element_Type => String);

   Forest : String_Vectors.Vector;
   Max_Square_Length : Integer := 0;

   function Part_One return Integer is
      Result : Integer := 0;
   begin
      for L in 2..Max_Square_Length loop
         for I in 1..Forest.Last_Index - L loop
            for J in 1..Forest.Element (I)'Last - L loop
               if Forest (I)(J) = '#'
                  and then Forest (I)(J + L) = '#'
                  and then Forest (I + L)(J) = '#'
                  and then Forest (I + L)(J + L) = '#' 
               then
                  Result := Result + 1;
               end if;
            end loop;
         end loop;
      end loop;

      return Result;
   end Part_One;

   -- I hate this solution
   function Part_Two return Integer is
      Result : Integer := 0;
   begin
      for L in 2..Max_Square_Length loop
         for R in 0..L - 1 loop
            for I in 1..Forest.Last_Index - L loop
               for J in 1..Forest.Element (I)'Last - L loop
                  if Forest (I)(J + R) = '#'
                     and then Forest (I + R)(J + L) = '#'
                     and then Forest (I + L)(J + L - R) = '#'
                     and then Forest (I + L - R)(J) = '#'
                  then
                     Result := Result + 1;
                  end if;
               end loop;
            end loop;
         end loop;
      end loop;
      return Result;
   end Part_Two;
begin
   Open (Input, In_File, Input_Name);
   while not End_Of_File (Input) loop
      Forest.Append (Get_Line (Input));
   end loop;
   -- Assuming there is at least one line
   Max_Square_Length := Integer'Min (Integer (Forest.Length), Forest.First_Element'Length);

   Put_Line ("Part One:" & Part_One'Image);
   Put_Line ("Part Two:" & Part_Two'Image);

   Close (Input);
end Main;
