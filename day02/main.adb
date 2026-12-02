with Ada.Text_IO; use Ada.Text_IO;
with Ada.Containers.Hashed_Maps;

procedure Main is
   type Color is
      (Red,
      Orange,
      Yellow,
      Green,
      Blue,
      Violet);

   Input : File_Type;
   Input_Name : constant String := "input";

   function Get_Distance (Cur, Next : Color) return Integer is
   begin
      return (Color'Pos (Next) - Color'Pos (Cur) - 1) mod 6 + 1;
   end Get_Distance;

   function Character_To_Color (Char : Character) return Color is
   begin
      Case Char is
         when 'r' => return Red;
         when 'o' => return Orange;
         when 'y' => return Yellow;
         when 'g' => return Green;
         when 'b' => return Blue;
         when 'v' => return Violet;
         when others => raise Constraint_Error with "Invalid Color";
      end case;
   end Character_To_Color;

   -- Also Part One
   function Part_One (Instructions : String) return Integer is
      Cur : Color;
      Prev : Color := Red;

      Distance : Integer := 0;
   begin
      for I in Instructions'Range loop
         Cur := Character_To_Color (Instructions (I));

         Distance := Distance + Get_Distance (Prev, Cur);

         Prev := Cur;
      end loop;

      return Distance;
   end Part_One;

   function Part_Two (Instructions : String) return Integer is
      Count_Arr : array (Color) of Integer := (others => 0);
      Cur : Color;
      Next : Color;
      Max_Distance : Integer := 0;

      Distance : Integer := 0;
   begin
      for I in Instructions'Range loop
         Cur := Character_To_Color (Instructions (I));

         Count_Arr (Cur) := Count_Arr (Cur) + 1;
      end loop;

      Cur := Red; -- start pos
      for I in Instructions'Range loop
         Max_Distance := 0;
         for Col in Color loop
            if Count_Arr (Col) /= 0 and then Get_Distance (Cur, Col) > Max_Distance then
               Max_Distance := Get_Distance (Cur, Col);
               Next := Col;
            end if;
         end loop;

         Count_Arr (Next) := Count_Arr (Next) - 1;
         Cur := Next;
         Distance := Distance + Max_Distance;
      end loop;

      return Distance;
   end Part_Two;

begin
   Open (Input, In_File, Input_Name);

   declare
      Instructions : constant String := Get_Line (Input);
   begin
      Put_Line ("Part One:" & Part_One (Instructions)'Image);
      Put_Line ("Part Two:" & Part_Two (Instructions)'Image);
   end;

   Close (Input);
end Main;
