with Ada.Text_IO; use Ada.Text_IO;
with Ada.Strings.Unbounded; use Ada.Strings.Unbounded;

procedure Main is
   Input : File_Type;

   function Is_Column_Valid
      (Barcode : String;
      Period : Positive;
      Offset : Natural) 
      return Boolean
      with Pre => Offset < Period is

      Expected : Character := '?';
      Idx : Positive := Barcode'First + Offset;
      Valid : Boolean := true;
   begin
      while Idx <= Barcode'Last loop

         if Barcode (Idx) /= '?' then
            if Expected = '?' then
               Expected := Barcode (Idx);
            elsif Barcode (Idx) /= Expected then
               Valid := false;
               exit;
            end if;
         end if;

         Idx := Idx + Period;
      end loop;

      return Valid;
   end Is_Column_Valid;

   function Is_Pattern_Valid
      (Barcode : String;
      Period : Positive)
      return Boolean is
   begin
      return (for all Offset in 0..Period-1 => Is_Column_Valid (Barcode, Period, Offset));
   end Is_Pattern_Valid;

   function Solve_Barcode
      (Barcode : String) 
      return Integer is
   begin
      if Barcode'Length = 0 then
         return 0;
      end if;

      for L in Barcode'Range loop
         if Is_Pattern_Valid (Barcode, L) then
            return L;
         end if;
      end loop;

      return Barcode'Last;
   end Solve_Barcode;

   Part_One : Integer := 0;
   Full_Barcode : Unbounded_String;
begin
   Open (Input, In_File, "input");

   while not End_Of_File (Input) loop
      Part_One := Part_One + Solve_Barcode (Get_Line (Input));
   end loop;
   Put_Line ("Part One:" & Part_One'Image);
   Reset (Input);

   while not End_Of_File (Input) loop
      Append (Full_Barcode, Get_Line (Input));
   end loop;
   Put_Line ("Part Two:" & Solve_Barcode (To_String(Full_Barcode))'Image);

   Close (Input);
end Main;
